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
  set page(paper:"us-letter",margin:1.25in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:27.6pt,below:lead,sticky:true)
  show heading.where(level:1):set text(style:"normal")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):h=>block(width:100%,upper(h.body))
  set figure(gap:6pt)
  show image.where(alt:none):set image(alt:"Description not supplied.")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show footnote.entry:e=>context{if mode!="figures" or not query(<socdev-source-footnote>).any(x=>x.value==e.note.location()){e}}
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
    if present("abstract") and present("body"){pagebreak(weak:true)}
  }
  let appendix()=if present("appendix"){{
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:"Appendix")
    show heading.where(level:1):h=>block([Appendix #counter(heading).display("A") #h.body])
    s("appendix")
  }}
  let content-flow()={s("body");s("figures");s("tables");appendix()}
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
      if f.kind==image or (f.kind==table and not source-only){
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        let b=if p==none{f.body}else{p.body}
        let c=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let descriptions=alt-values(b).filter(has).filter(a=>a!=number-text(c))
        let a=if descriptions.len()>0{descriptions.join("; ")}else{none}
        pdf.artifact([#metadata((kind:f.kind,n:n,b:b,c:c,alt:a,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<socdev-art>])
        if not source-only{
          let label=if f.kind==image{"Figure"}else{"Table"}
          if f.kind==image{block(width:100%,above:6pt,below:6pt,align(center,[#label #n#if c!=none{[: #c]} (supplied separately)]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Insert Table #n here]))}
        }
      }else if not source-only{f}
    }
    if not source-only{
      show table:t=>context{pdf.artifact([#metadata((kind:table,n:none,b:t,c:none,alt:none,note:none,translated:none,footnotes:none))<socdev-art>]);block([Uncaptioned table follows the references.])}
      body
    }else{
      show heading:none
      show text:none
      show raw:none
      show math.equation:none
      show line:none
      show table:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<socdev-source-footnote>])}
      show list:none
      show enum:none
      show ref:none
      show parbreak:none
      show pagebreak:none
      body
    }
  }
  if mode=="title"{
    let correspondence=authors.filter(a=>a.at("corresponding",default:false))
    if correspondence.len()==0{correspondence=authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
    let info=correspondence.map(a=>(a.name,a.at("address",default:""),a.at("email",default:"")).filter(has).join(", ")).join("; ")
    if named and (has(info) or present("acknowledgements") or present("funding")){
      title(t:[#meta.title#footnote(numbering:n=>"*",[
        #if has(info){[Correspondence: #info.]}
        #if present("acknowledgements"){[ #s("acknowledgements")]}
        #if present("funding"){[ #s("funding")]}
      ])])
    }else{title()}
    ident()
    if has(g("running_title")){block([Running head: #g("running_title")])}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    if named{section("Competing interests","conflicts");section("Data availability","data-availability");section("AI declaration","ai-declaration")}
  }
  else if mode=="figures"{
    title(t:[Figures])
    collect-images(content-flow(),source-only:true)
    context{
      for (i,x) in query(<socdev-art>).filter(x=>x.value.kind==image).enumerate(){
        if i>0{pagebreak(weak:true)}
        let r=x.value
        figure(r.b,kind:image,numbering:none,caption:none,alt:if has(r.alt){r.alt}else if r.c!=none{number-text(r.c)}else{"Illustration"})
        block(width:100%,sticky:true,[Figure #r.n#if r.c!=none{[: #r.c]}])
        block([Alt text: #if has(r.alt){r.alt}else{[Description not supplied.]}])
        if r.translated!=none{r.translated}
        if r.note!=none{r.note}
        if r.footnotes!=none{r.footnotes}
      }
    }
  }
  else if mode=="supplement"{title(t:[Supplementary material]);s("supplement");refs()}
  else{
    front()
    if mode=="complete"{content-flow()}else{collect-images(content-flow())}
    if named{section("Acknowledgments","acknowledgements");section("Funding","funding")}
    section("Competing interests",safe("conflicts"))
    section("Data availability",safe("data-availability"))
    section("AI declaration",safe("ai-declaration"))
    refs()
    if mode!="complete"{context{
      for x in query(<socdev-art>).filter(x=>x.value.kind==table){
        let r=x.value
        pagebreak(weak:true)
        if r.n!=none{block(width:100%,sticky:true,[Table #r.n#if r.c!=none{[: #r.c]}])}
        r.b
        if r.translated!=none{r.translated}
        if r.note!=none{r.note}
        if r.footnotes!=none{r.footnotes}
      }
    }}
    if mode=="complete"{section("Supplementary material","supplement")}
    else if present("supplement"){block([Supplementary material is supplied separately.])}
  }
}
