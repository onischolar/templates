#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:if g("numbered_sections",d:false){"1.1"}else{none})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:27.6pt,below:lead,sticky:true)
  show heading.where(level:1):set text(style:"normal")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading:set par(first-line-indent:0pt)

  set figure(gap:6pt)
  show image.where(alt:none):set image(alt:"Description not supplied.")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:5pt)
  show figure.caption:set text(size:10pt,weight:"bold")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show table.cell:set text(size:10pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show footnote.entry:e=>context{if mode!="figures" or not query(<qjps-source-footnote>).any(x=>x.value==e.note.location()){e}}
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,align(center,strong(t)))}
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let ident()=if named{
    let corr=authors.position(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.position(a=>has(a.at("email",default:"")))}
    for (i,a) in authors.enumerate(){
      let aff=a.affiliation_list.map(u=>u.at("name",default:"")).join("; ")
      let details=(aff,a.at("email",default:""),a.at("address",default:""),a.at("phone",default:""),a.at("orcid",default:""),a.at("present_address",default:"")).filter(has)
      block(width:100%,align(center,[#a.name#if i==corr{[ (Corresponding author)]}]))
      if details.len()>0{block(width:100%,align(center,details.join("; ")))}
    }
    section("Author note","author-note")
  }
  let front()={
    title()
    if named{ident()}
    if present("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
    if g("results_blind",d:false){block([Results-blind submission.])}
  }
  let appendix()=if present("appendix"){{
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:"Appendix")
    show heading.where(level:1):h=>block([Appendix #counter(heading).display("A") #h.body])
    s("appendix")
  }}
  let content-flow()={
    {
      show heading.where(level:1):h=>if lower(number-text(h.body))=="introduction"{[]}else{h}
      s("body")
    }
    s("figures");s("tables")
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let alt-values(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let kids=c.at("children",default:())
    if c.has("body"){kids.push(c.body)}
    kids.map(alt-values).flatten()
  }
  let collect-images(body,source-only:false)={
    show figure.where(kind:image):set figure(alt:"Illustration")
    show figure.where(kind:table):set figure(alt:"Table") if source-only
    show figure:f=>context{
      if f.kind==image{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        let b=if p==none{f.body}else{p.body}
        let c=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let descriptions=alt-values(b).filter(has).filter(a=>a!=number-text(c))
        let a=if descriptions.len()>0{descriptions.join("; ")}else{none}
        pdf.artifact([#metadata((kind:f.kind,n:n,b:b,c:c,alt:a,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<qjps-art>])
        if not source-only{
          let label=if f.kind==image{"Figure"}else{"Table"}
          if f.kind==image{block(width:100%,above:6pt,below:6pt,align(center,[#label #n#if c!=none{[: #c]} (supplied separately)]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Insert Table #n here]))}
        }
      }else if not source-only{f}
    }
    if not source-only{
      body
    }else{
      show heading:none
      show text:none
      show raw:none
      show math.equation:none
      show line:none
      show table:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<qjps-source-footnote>])}
      show list:none
      show enum:none
      show ref:none
      show parbreak:none
      show pagebreak:none
      body
    }
  }
  if mode=="title"{
    title();ident()
    if has(g("word_count")){block([Word count: #g("word_count")])}
    if named{section("Acknowledgments","acknowledgements");section("Funding","funding");section("Competing interests","conflicts");section("Data availability","data-availability");section("AI declaration","ai-declaration")}
  }
  else if mode=="cover"{if named{title(t:[Cover letter]);ident();s("cover-letter")}}
  else if mode=="appendix"{title(t:[Online appendix]);appendix();refs()}
  else if mode=="figures"{
    title(t:[Figures])
    collect-images(content-flow(),source-only:true)
    context{
      for (i,x) in query(<qjps-art>).filter(x=>x.value.kind==image).enumerate(){
        if i>0{pagebreak(weak:true)}
        let r=x.value
        figure(r.b,kind:image,numbering:none,caption:none,alt:if has(r.alt){r.alt}else if r.c!=none{number-text(r.c)}else{"Illustration"})
        block(width:100%,sticky:true,text(size:10pt,weight:"bold",[Figure #r.n#if r.c!=none{[: #r.c]}]))
        if has(r.alt){block([Alt text: #r.alt])}
        if r.translated!=none{r.translated}
        if r.note!=none{r.note}
        if r.footnotes!=none{r.footnotes}
      }
    }
  }
  else if mode=="supplement"{title(t:[Supplementary material]);s("supplement");if named{section("Replication materials","replication-materials")};refs()}
  else{
    front()
    if mode=="final"{collect-images(content-flow())}else{content-flow()}
    if named{section("Acknowledgments","acknowledgements");section("Funding","funding")}
    section("Preregistration",safe("preregistration"))
    section("Competing interests",safe("conflicts"))
    section("Data availability",safe("data-availability"))
    section("AI declaration",safe("ai-declaration"))
    refs()
    if mode=="complete"{appendix()}
    else if present("appendix"){block([The online appendix is supplied separately.])}
    if mode=="complete"{section("Supplementary material","supplement");if named{section("Replication materials","replication-materials");section("Cover letter","cover-letter")}}
    else if present("supplement") or (named and present("replication-materials")){block([Supplementary material is supplied separately.])}
    if mode!="complete" and named and present("cover-letter"){block([The cover letter is supplied separately.])}
  }
}
