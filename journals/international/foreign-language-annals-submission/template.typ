#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let mode=g("document_part",d:"manuscript")
  let named= not meta.is_blind and mode in ("accepted","review-copy","manuscript")
  let authors=if named{g("authors",d:())}else{()}
  let title=g("title")
  set document(title:title,author:authors.map(a=>a.name))
  let leading=15.6pt
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,justify:false,first-line-indent:(amount:0.5in,all:true))
  set heading(numbering:none)
  show heading.where(level:1):h=>block(width:100%,above:leading,below:leading,sticky:true,align(center,strong(h.body)))
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:2).or(heading.where(level:3)):set block(width:100%,above:leading,below:leading,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt)
  show heading.where(level:4):h=>[#strong[#h.body. ]]
  show heading.where(level:5):h=>[#strong[#emph[#h.body. ]]]
  show quote.where(block:true):q=>block(inset:(left:0.5in),{
    set par(first-line-indent:0pt,leading:leading,spacing:leading)
    q.body
    if q.attribution!=none{[ — #q.attribution]}
  })
  show figure:set align(left)
  show figure.where(kind:image).or(figure.where(kind:table)):set figure.caption(position:top)
  show figure.caption:c=>context if c.kind in (image,table){
    block(width:100%,sticky:true,{
      set par(first-line-indent:0pt,leading:leading,spacing:leading)
      [#strong[#c.supplement#if c.numbering!=none{[ #c.counter.display(c.numbering)]}]#linebreak()#emph(c.body)]
    })
  }else{c}
  set figure(gap:6pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  let section(label,k)=if has(s(k)){
    heading(numbering:none,label)
    s(k)
    parbreak()
  }
  let titleline(t)=block(width:100%,above:leading,below:leading,align(center,strong(t)))
  let names()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      align(center,a.name)
      for u in a.at("affiliation_list",default:()).map(v=>v.at("name",default:"")).filter(has){align(center,u)}
      if has(a.at("orcid",default:"")){align(center,[ORCID: #a.orcid])}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")){
      render-bib(s("bibliography"),size:12pt,leading:leading,entry-spacing:leading,hanging-indent:0.5in)
    }else{
      set par(first-line-indent:0pt,hanging-indent:0.5in)
      s("bib_manual")
    }
  }
  let is-major(h)=h.func()==heading and (h.fields().at("level",default:auto)==1 or (h.fields().at("level",default:auto)==auto and h.fields().at("depth",default:1)==1))
  let ap=s("appendix")
  let ap-count=if has(ap){calc.max(1,ap.fields().at("children",default:(ap,)).filter(is-major).len())}else{0}
  show ref:r=>context{
    let target=r.element
    if ap-count==1 and target!=none and target.func()==heading and target.level==1 and target.supplement==[Appendix] and r.form=="normal" and r.supplement==auto{
      link(r.target,[Appendix])
    }else{r}
  }
  let appendix()=if has(ap){
    let content=ap
    if not content.fields().at("children",default:(content,)).any(is-major){content=heading[Appendix]+content}
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context {
        let n=counter(heading).at(h.location()).first()
        block(width:100%,sticky:true,align(center,[
          #strong[Appendix#if ap-count>1{[ #numbering("A",n)]}]
          #if h.body!=[Appendix]{linebreak();strong(h.body)}
        ]))
      }
    }
    show heading.where(level:2):set heading(numbering:none)
    show heading.where(level:3):set heading(numbering:none)
    let an(n)=[#numbering("A",counter(heading).get().first())#n]
    set figure(numbering:an)
    set math.equation(numbering:n=>[(#an(n))])
    oni-run-in-headings(content)
  }
  set page(header-ascent:0.5in,header:context{
    set text(size:12pt)
    if has(g("running_head")){upper(g("running_head"))}
    h(1fr)
    counter(page).display("1")
  },numbering:none)
  let nc=counter("submission-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context{
    nc.step()
    context{
      let n=nc.get().first()
      [#metadata((n:n,body:f.body))<submission-endnote>#super(str(n))]
    }
  }
  let notes()=context{
    let entries=query(<submission-endnote>).map(v=>v.value)
    if entries.len()>0 or has(s("notes")){
      heading(numbering:none)[Notes]
      for n in entries.map(e=>e.n).dedup(){
        let e=entries.find(e=>e.n==n)
        block(width:100%,above:leading,{set par(first-line-indent:0pt);[#super(str(e.n)) #e.body]})
      }
      s("notes")
    }
  }
  if mode=="oasis"{
    titleline(title)
    s("oasis-summary")
  }else{
    titleline(title)
    names()
    if named{section("Author Note","author-note")}
    if has(s("abstract")){
      heading(numbering:none)[Abstract]
      {
        set par(first-line-indent:0pt)
        s("abstract")
      }
    }
    if meta.keywords_list.len()>0{block(width:100%,above:leading,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
    oni-run-in-headings(s("body"))
    section("Pedagogical Implications","pedagogical-implications")
    section("Conclusion","conclusion")
    s("figures")
    s("tables")
    notes()
    if named{
    section("Acknowledgements","acknowledgements")
    section("Funding","funding")
    section("Author contributions","author-contributions")
    section("Competing interests","conflicts")
  }
    section("Declaration of generative AI use","ai-declaration-blind")
    refs()
    appendix()
    if has(s("oasis-summary")){block(above:leading,emph[The OASIS summary is submitted separately after acceptance. Select OASIS summary under Export file.])}
  }
}
