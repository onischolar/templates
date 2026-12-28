#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named = not meta.is_blind
  let authors=if named{g("authors",d:())}else{()}
  let title=g("title")
  let short=g("short_title")
  set document(title:title,author:authors.map(a=>a.name))
  let leading=15.6pt
  let header= context {
    set text(font:latin-sans,size:10pt)
    if has(short){if counter(page).get().first()==1{[Running head: ]};upper(short)}
    h(1fr)
    counter(page).display("1")
  }
  set page(paper:"us-letter",margin:1in,header:header,header-ascent:0.5in)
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
  show quote.where(block:true):set par(first-line-indent:0pt,leading:leading,spacing:leading)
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
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  let centerline(t)=block(width:100%,above:leading,below:leading,align(center,t))
  let section(label,k)=if has(s(k)){
    heading(numbering:none,label)
    s(k)
    parbreak()
  }
  let front()={
    set par(first-line-indent:0pt,leading:leading,spacing:leading)
    v(1.25in)
    if has(g("word_count")){centerline(strong([Word count: #g("word_count")]))}
    if has(g("article_type")){centerline(g("article_type"))}
    v(leading)
    if has(title){centerline(title)}
    if authors.len()>0{
      v(leading)
      centerline(authors.map(a=>a.name).join(", "))
      for u in authors.map(a=>a.at("affiliation_list",default:()).map(x=>x.at("name",default:""))).flatten().filter(has).dedup(){centerline(u)}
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
  let single-appendix=ap-count+int(has(s("supplement")))==1
  show ref:r=>context{
    let target=r.element
    if single-appendix and target!=none and target.func()==heading and target.level==1 and target.supplement==[Appendix] and r.form=="normal" and r.supplement==auto{
      link(r.target,[Appendix])
    }else{r}
  }
  let appendix()=if has(s("appendix")) or has(s("supplement")){
    let content=if has(s("appendix")){s("appendix")}else{[]}
    if has(s("appendix")){
      let original=content.fields().at("children",default:(content,))
      if not original.any(is-major){content=heading[Appendix]+content}
    }
    if has(s("supplement")){
      content+=heading[Supplementary material]
      content+=block(width:100%,above:leading,emph[Supplementary files are not accepted by IRRODL. This material is retained here as an appendix.])
      content+=s("supplement")
    }
    let nodes=content.fields().at("children",default:(content,))
    let total=nodes.filter(is-major).len()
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
          #strong[Appendix#if total>1{[ #numbering("A",n)]}]
          #if h.body!=[Appendix]{linebreak();strong(h.body)}
        ]))
      }
    }
    show heading.where(level:2):set heading(numbering:none)
    show heading.where(level:3):set heading(numbering:none)
    let an(n)=[#numbering("A",counter(heading).get().first())#n]
    set figure(numbering:an)
    set math.equation(numbering:n=>[(#an(n))])
    if total==0{heading[Appendix]}
    oni-run-in-headings(content)
  }
  let nc=counter("irrodl-note")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context{
    nc.step()
    context{
      let n=nc.get().first()
      [#metadata((n:n,body:f.body))<irrodl-endnote>#super(numbering("i",n))]
    }
  }
  let notes()=context{
    let entries=query(<irrodl-endnote>).map(v=>v.value)
    if entries.len()>0 or has(s("endnotes")){
      heading(numbering:none)[Endnotes]
      for e in entries{
        block(width:100%,above:leading,{set par(first-line-indent:0pt);[#super(numbering("i",e.n)) #e.body]})
      }
      s("endnotes")
    }
  }
  front()
  if has(s("abstract")) or meta.keywords_list.len()>0{
    pagebreak(weak:true)
    set par(first-line-indent:0pt)
    heading(numbering:none)[Abstract]
    s("abstract")
    parbreak()
    if meta.keywords_list.len()>0{block(width:100%,above:leading,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  if has(s("body")){
    pagebreak(weak:true)
    if has(title){centerline(strong(title))}
    oni-run-in-headings(s("body"))
  }
  s("figures")
  s("tables")
  if named{
    section("Acknowledgements","acknowledgements")
    section("Funding","funding")
    section("Author contributions","author-contributions")
    section("Ethics approval","ethics")
    section("Competing interests","conflicts")
  }
  section("AI Declaration","ai-declaration-blind")
  section("Data availability","data-availability-blind")
  refs()
  appendix()
  notes()
}
