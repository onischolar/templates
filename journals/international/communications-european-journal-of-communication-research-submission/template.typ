#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults.with(quote-inset:(left:.5in))
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:1):set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:2):set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:3):set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:3):set par(first-line-indent:0pt)
  show heading.where(level:4):it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  show heading.where(level:6):set text(size:12pt,weight:"bold",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure:set align(left)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:it=>context {
    if it.kind in (image,table) {
      block(width:100%,below:5pt,sticky:true,[#strong[#it.supplement #it.counter.display(it.numbering)]#linebreak()#emph(it.body)])
    } else {it}
  }
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let section(t,k)=if present(k){heading(t);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,align(center,strong(meta.title)))}
  let identity()=if named{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    for a in people{
      block(width:100%,align(center,strong(a.name)))
      for u in a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.name}).filter(has).dedup(){block(width:100%,align(center,u))}
      for field in (a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")){if has(field){block(width:100%,align(center,field))}}
      if a.at("corresponding",default:false){block([Corresponding author])}
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
    }
    if has(g("word_count")){block([Word count: #g("word_count")])}
    section("Contact details","contact-details")
    section("Author note","author-note")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    pagebreak(weak:true)
    heading[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let declarations()={
    if named{
      for (label,key) in (("Acknowledgments","acknowledgements"),("Funding","funding"),("Author contributions","author-contributions"),("Ethics","ethics"),("Conflicts of interest","conflicts"),("Data availability","data-availability"),("AI disclosure","ai-use")){section(label,key)}
    }else{
      section("Ethics","anonymous-ethics")
      section("Data availability","anonymous-data-availability")
      section("AI disclosure","anonymous-ai-use")
    }
  }
  let appendix()=if present("appendix"){
    let material=s("appendix")
    let pieces=if material.func()==[].func(){material.children}else{(material,)}
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    let n=calc.max(1,starts.len())
    let prefix=if starts.len()>0{pieces.slice(0,starts.first())}else{()}
    for i in range(n){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let payload=if starts.len()>0{pieces.slice(starts.at(i)+1,starts.at(i+1,default:pieces.len()))}else{pieces}
      if i==0{prefix.join()}
      if starts.len()>0{
        let old=pieces.at(starts.at(i))
        let label=old.at("label",default:none)
        let h=heading(level:1,numbering:_=>[Appendix#if n>1{[ #letter]}#linebreak()],supplement:[Appendix],old.body)
        if label==none{h}else{[#h#label]}
      }else{heading[Appendix]}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:k=>[#letter#k])
        set math.equation(numbering:k=>[(#letter#k)])
        oni-run-in-headings(payload.join())
      }
    }
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body,source-only:false)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if f.kind==image{
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let caption=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let alts=graphic-alt(original).filter(v=>has(v) and v!=number-text(caption))
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        pdf.artifact([#metadata((n:n,body:original,title:caption,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[] }else{p.footnotes},supplement:f.supplement,alts:alts))<comm-image>])
        if not source-only{
          block(width:100%,above:6pt,below:6pt,sticky:true,[
            Insert Figure #n here.
            #if has(caption){linebreak();strong([Figure #n]);linebreak();emph(caption)}
            #if p!=none{if has(p.translated){linebreak();p.translated};if has(p.note){linebreak();p.note}}
          ])
          if alts.len()>0{block([Alt text: #alts.join("; ")])}
        }
      }else if not source-only{f}
    }
    if source-only{
      show image:i=>pdf.artifact([#metadata((n:none,body:i,title:none,translated:none,note:none,footnotes:[],supplement:[Figure],alts:graphic-alt(i).filter(has)))<comm-image>])
      show table:none
      set heading(outlined:false,bookmarked:false)
      show text:none
      show raw:none
      show quote:q=>q.body
      show line:none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<comm-source-footnote>])}
      show list:none
      show enum:none
      show parbreak:none
      show pagebreak:none
      pdf.artifact(body)
    }else{body}
  }
  let figures()=context{
    for (i,r) in query(<comm-image>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      {
        set figure(numbering:_=>r.n,supplement:r.supplement,alt:if r.alts.len()>0{r.alts.join("; ")}else if has(r.title){number-text(r.title)}else{none})
        if r.n==none{r.body}else{oni-figure(r.body,kind:image,caption:r.title)}
      }
      if has(r.translated){block(r.translated)}
      if has(r.note){block(r.note)}
      if has(r.footnotes){r.footnotes}
      if r.alts.len()>0{block([Alt text: #r.alts.join("; ")])}
    }
  }
  let body()={oni-run-in-headings(s("body"));s("figures");s("tables")}
  if mode=="title"{title();identity();declarations();return}
  if mode=="figures"{set footnote.entry(separator:none,clearance:0pt,gap:0pt);show footnote.entry:none;capture({body();appendix()},source-only:true);figures();return}
  if mode=="supplement"{heading[Supplementary material];s("supplement");references();return}
  title()
  identity()
  section("Abstract","abstract")
  if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  if mode=="complete"{body()}else{capture(body())}
  declarations()
  references()
  if mode=="complete"{appendix()}else{capture(appendix())}
  if present("supplement"){
    if mode=="complete"{section("Supplementary material","supplement")}
    else{block([Supplementary material is submitted separately.])}
  }
}
