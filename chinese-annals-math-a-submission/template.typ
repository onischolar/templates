#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let authors = if meta.is_blind { () } else { meta.authors }
  let get(key) = meta.at(key, default:"")
  set document(title:meta.title, author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:2em,leading:12pt,spacing:12pt)
  let group(x)=block(breakable:true,{set par(first-line-indent:0pt);x})
  let tag(label,value)=group([#strong(label)#value])
  let people(en:false) = {
    let name = if en {"name_en"}else{"name"}
    let a = authors.filter(x=>x.at(name,default:"")!="")
    let names = a.map(x=>x.at(name))
    let units = a.map(x=>x.at("affiliation_list",default:()).map(u=>u.at(if en{"name_en"}else{"name"},default:""))).flatten().filter(x=>x!="").dedup()
    if names.len()>0 {align(center,group(names.join(if en {", "}else{"，"})))}
    if units.len()>0 {align(center,group(units.join(if en {"; "}else{"；"})))}
  }
  show heading: set par(first-line-indent:0pt)
  show heading: set block(sticky:true,above:12pt,below:12pt)
  show heading: set text(font:zh-sans,size:12pt,weight:"bold")
  set heading(numbering:"1.1.1")
  set math.equation(numbering:"(1)",number-align:end,supplement:[式])
  show figure.where(kind:image): set figure(supplement:[图])
  show figure.where(kind:table): set figure(supplement:[表])
  show figure.caption: set par(first-line-indent:0pt,justify:false)
  show footnote.entry: set par(first-line-indent:0pt)
  align(center,group(text(font:zh-sans,size:17pt,weight:"bold",meta.title)))
  people()
  if "abstract" in slots {tag([摘　要：],slots.abstract)}
  if meta.keywords_list.len()>0 {tag([关键词：],meta.keywords_list.join("；"))}
  if get("msc_2000")!="" {tag([MSC 2000 主题分类号：],get("msc_2000"))}
  if get("clc")!="" {tag([中图分类号：],get("clc"))}
  {
    set text(font:latin-serif,lang:"en")
    if get("title_en")!="" {align(center,group(text(size:15pt,weight:"bold",get("title_en"))))}
    people(en:true)
    if "abstract-en" in slots {tag([Abstract: ],slots.at("abstract-en"))}
    if meta.keywords_en_list.len()>0 {tag([Keywords: ],meta.keywords_en_list.join("; "))}
  }
  {
    // Keep numeric citation marks on the line; ordinary exponents and notes stay superscripted.
    show super: it=>{
      let parts=if it.body.has("children"){it.body.children}else{(it.body,)}
      let source=parts.map(x=>if x.has("text"){x.text}else{""}).join("")
      if source.starts-with("[") and source.ends-with("]"){it.body}else{it}
    }
    slots.body
  }
  if not meta.is_blind and "acknowledgements" in slots {
    heading(numbering:none)[致谢]
    slots.acknowledgements
  }
  if "appendix" in slots {
    heading(numbering:none)[附录]
    {set heading(numbering:"A.1");counter(heading).update(0);slots.appendix}
  }
  if slots.bibliography!=none {
    heading(numbering:none)[参考文献]
    render-bib(slots.bibliography,size:12pt,leading:12pt,entry-spacing:12pt,hanging-indent:24pt)
  }
}
