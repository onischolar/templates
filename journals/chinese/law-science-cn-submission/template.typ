#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:), slots:(:)) = {
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E6%B3%95%E5%AD%A6%E5%BC%95%E6%B3%A8%E6%89%8B%E5%86%8C%EF%BC%88%E7%AC%AC%E4%BA%8C%E7%89%88%EF%BC%8C%E5%A4%9A%E8%AF%AD%E8%A8%80%EF%BC%89/%E6%B3%95%E5%AD%A6%E5%BC%95%E6%B3%A8%E6%89%8B%E5%86%8C%EF%BC%88%E7%AC%AC%E4%BA%8C%E7%89%88%EF%BC%8C%E5%A4%9A%E8%AF%AD%E8%A8%80%EF%BC%89.csl")
  let emit-auto = other-style and slots.bib_entries.len()>0
  show: oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let named=not meta.is_blind
  let authors=meta.authors
  let units=authors.map(a=>a.affiliation_list.map(u=>u.name)).flatten().filter(x=>x!="").dedup()
  let plain(c)=block(width:100%,{set par(first-line-indent:0pt,justify:false);c})
  set document(title:meta.title,author:if named {authors.map(a=>a.name)} else {()})
  set page(paper:"a4",margin:(x:25mm,top:25mm,bottom:28mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
  let num(..values)={
    let ns=values.pos()
    let n=ns.last()
    if ns.len()==1 {numbering("一",n)+"、"}
    else if ns.len()==2 {"（"+numbering("一",n)+"）"}
    else if ns.len()==3 {str(n)+"."}
    else {"（"+str(n)+"）"}
  }
  set heading(numbering:num)
  show heading:it=>block(width:100%,above:9pt,below:6pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:6pt)
    let n=if it.numbering==none {[]} else {context [#counter(heading).display(it.numbering)#h(.35em)]}
    align(if it.level==1 {center} else {left},text(font:if it.level<=2 {zh-strong} else {zh-serif},size:if it.level==1 {14pt} else {12pt},
      weight:if it.level<=2 {"bold"} else {"regular"},[#n#it.body]))
  })
  set footnote(numbering:"〔1〕")
  let star(_)=text("*")
  let targets=slots.at("bib_entries",default:()).filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show footnote.entry:e=>{
    set text(font:zh-serif,size:9pt)
    show link:l=>if not other-style and l.dest in targets {l.body}else{l}
    e
  }
  let flatten(b)={
    if b.func()==footnote {flatten(b.body)}
    else if not other-style and b.func()==link and b.dest in targets {flatten(b.body)}
    else if b.func()==[].func() {b.children.map(flatten).join()}
    else if b.func()==par {par(flatten(b.body))}
    else {b}
  }
  let notes(b)={
    if b.func()==footnote {footnote(flatten(b.body))}
    else if b.func()==[].func() {b.children.map(notes).join()}
    else if b.func()==par {par(notes(b.body))}
    else {b}
  }
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set footnote.entry(indent:0pt,gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  set figure(gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  set math.equation(numbering:"(1)",supplement:[式])
  let details=(get("author_bio"),get("funding"),get("contact")).filter(x=>x!="").join("；")
  align(center,plain([#text(font:zh-strong,size:20pt,weight:"bold",meta.title)#if named and details not in (none,"",[]) {footnote(numbering:star,details)}]))
  if named and details not in (none,"",[]) {counter(footnote).update(0)}
  if named and authors.len()>0 {
    align(center,plain(text(size:14pt,authors.map(a=>a.name).join("　"))))
    if units.len()>0 {align(center,plain(text(size:10.5pt,units.join("；"))))}
  }
  if "abstract" in slots {plain([#strong[〖内容摘要〗]#slots.abstract])}
  if meta.keywords_list.len()>0 {plain([#strong[〖关键词〗]#meta.keywords_list.join("　")])}
  v(6pt)
  {
    show link:l=>if not other-style and l.dest in targets {l.body}else{l}
    notes(slots.body)
    if named and "acknowledgements" in slots {heading(numbering:none)[致谢];notes(slots.acknowledgements)}
    if "appendix" in slots {
    let appendix-content = slots.appendix
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        notes(appendix-content)
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
    let manual=slots.at("bib_manual",default:none)
    if emit-auto {parbreak();slots.at("bibliography",default:none)} else if manual not in (none,[],[ ]) {footnote(manual)}
  }
  if get("title_en")!="" or "abstract-en" in slots or meta.keywords_en_list.len()>0 {
    v(6pt)
    set text(font:latin-serif,size:12pt,lang:"en")
    if get("title_en")!="" {align(center,plain(text(size:14pt,weight:"bold",get("title_en"))))}
    if named {
      let names=authors.map(a=>a.at("name_en",default:"")).filter(x=>x!="")
      if names.len()>0 {align(center,plain(names.join(", ")))}
      let us=authors.map(a=>a.affiliation_list.map(u=>u.at("name_en",default:""))).flatten().filter(x=>x!="").dedup()
      if us.len()>0 {align(center,plain(text(size:10.5pt,us.join("; "))))}
    }
    if "abstract-en" in slots {plain([#strong[Abstract:] #slots.at("abstract-en")])}
    if meta.keywords_en_list.len()>0 {plain([#strong[Keywords:] #meta.keywords_en_list.join("; ")])}
  }
}
