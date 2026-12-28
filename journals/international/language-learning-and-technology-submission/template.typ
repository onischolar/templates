#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let mode = g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("accepted", "review-copy", "manuscript",)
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
  titleline(title)
  names()
  if named{section("Author Note","author-note")}
  if has(s("abstract")) or meta.keywords_list.len()>0{
    pagebreak(weak:true)
    heading(numbering:none)[Abstract]
    {
      set par(first-line-indent:0pt)
      s("abstract")
    }
    parbreak()
    if meta.keywords_list.len()>0{block(width:100%,above:leading,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let body-with-ai()={
    let material=s("body")
    let ai=s("ai-declaration-blind")
    if not has(ai){oni-run-in-headings(material)}
    else{
      let nodes=if has(material){material.fields().at("children",default:(material,))}else{()}
      let lev(h)=h.at("level",default:auto)
      let depth(h)=if lev(h)==auto{h.at("depth",default:1)}else{lev(h)}
      let method(h)=if h.func()==heading{
        let name=lower(number-text(h.body))
        name.starts-with("method") or name.starts-with("material and method") or name.starts-with("materials and method") or name.starts-with("research method") or name.starts-with("research design")
      }else{false}
      let start=nodes.position(method)
      let disclosure=[#parbreak()#strong[AI use disclosure.] #ai#parbreak()]
      if start==none{
        let end=nodes.position(h=>if h.func()==heading{
          let title=lower(number-text(h.body))
          title.starts-with("result") or title.starts-with("finding") or title.starts-with("discussion") or title.starts-with("conclusion")
        }else{false})
        let split=if end==none{nodes.len()}else{end}
        oni-run-in-headings(nodes.slice(0,split).join()+heading(numbering:none)[Methods]+disclosure+nodes.slice(split).join())
      }else{
        let level=depth(nodes.at(start))
        let stop=range(start+1,nodes.len()).find(j=>nodes.at(j).func()==heading and depth(nodes.at(j))<=level)
        let split=if stop==none{nodes.len()}else{stop}
        oni-run-in-headings(nodes.slice(0,split).join()+disclosure+nodes.slice(split).join())
      }
    }
  }
  if has(s("body")) or has(s("ai-declaration-blind")){
    pagebreak(weak:true)
    titleline(title)
    body-with-ai()
  }
  s("figures")
  s("tables")
  section("Data availability","data-availability-blind")
  if named{
    section("Acknowledgements","acknowledgements")
    section("Funding","funding")
    section("Author contributions","author-contributions")
    section("Competing interests","conflicts")
  }
  refs()
  appendix()
}
