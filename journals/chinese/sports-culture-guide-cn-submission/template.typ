#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let val(k,d:"") = meta.at(k,default:d)
  let slot(k) = slots.at(k,default:none)
  let ok(x) = x not in (none,"",[],[ ])
  let named = not meta.is_blind
  let au = if named {meta.authors} else {()}
  let raw = au.map(a=>a.at("affiliation_list",default:())).flatten()
  let units = raw.map(u=>u.name).filter(ok).dedup()
  let unit-en(u) = {
    let x = raw.find(x=>x.name == u and ok(x.at("name_en",default:"")))
    if x != none {x.name_en}
  }
  let name(a,en:false) = {
    let n = if en {a.at("name_en",default:"")} else {a.name}
    let ids = a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x == u)+1))
    [#n#if units.len() > 1 and ids.len() > 0 {super(ids.join(","))}]
  }
  set document(title:meta.title,author:au.map(a=>a.name))
  let frame = (paper:"a4",margin:(x:20mm,y:25mm),numbering:"1",number-align:bottom+center)
  set page(..frame,columns:2)
  set columns(gutter:5mm)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.8pt,spacing:6.8pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",at:left,pitch:17pt,after:5pt,sticky:false) = block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:at == left)
    align(at,c)
  })
  let front() = {
    if ok(val("clc")) {row([中图分类号：#val("clc")],size:9pt,pitch:14pt)}
    row(meta.title,font:zh-strong,size:22pt,weight:"bold",at:center,pitch:32pt,after:14pt,sticky:true)
    if au.len() > 0 {row(au.map(a=>name(a)).join(h(1.5em)),font:zh-fangsong,size:16pt,at:center,pitch:23pt,after:5pt,sticky:units.len() > 0)}
    if units.len() > 0 {
      let lines = units.enumerate().map(((i,u))=>[#if units.len() > 1 {[#(i+1). ]}#u])
      row([（#lines.join([；#linebreak()])）],font:zh-fangsong,at:center,after:9pt)
    }
    block(width:100%,inset:(left:7.5mm,right:7.5mm),{
      if ok(slot("abstract")) {row([#text(font:zh-strong)[摘要：]#slot("abstract")],font:zh-kai)}
      if meta.keywords_list.len() > 0 {row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],font:zh-kai,after:10pt)}
      if ok(val("title_en")) {row(val("title_en"),font:latin-serif,size:14pt,weight:"bold",at:center,pitch:19pt,sticky:true)}
      let en-au = au.filter(a=>ok(a.at("name_en",default:"")))
      if en-au.len() > 0 {row(en-au.map(a=>name(a,en:true)).join(h(1em)),font:latin-serif,size:11pt,at:center,pitch:17pt,sticky:true)}
      let en-units = ()
      for (i,u) in units.enumerate() {if ok(unit-en(u)){en-units.push([#if units.len() > 1 {[#(i+1). ]}#unit-en(u)])}}
      if en-units.len() > 0 {row([(#en-units.join([;#linebreak()]))],font:latin-serif,at:center,after:6pt)}
      if ok(slot("abstract-en")) {row([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif)}
      if meta.keywords_en_list.len() > 0 {row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
    })
  }
  let notes = ()
  if named {
    for (k,label) in (("funding","基金项目"),("author_bio","第1作者简介"),("corresponding_info","通信作者"),("first_author_email","第一作者邮箱"),("first_author_phone","第一作者电话")) {
      if ok(val(k)){notes.push([#text(font:zh-strong)[#label：]#val(k)])}
    }
  }
  show footnote.entry:set text(font:zh-fangsong,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt,justify:false)
  set heading(numbering:"1.1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6.8pt,spacing:6.8pt,justify:false)
  show heading:set block(above:6.8pt,below:6.8pt,sticky:true)
  set figure(numbering:"1")
  show figure:set block(above:6.8pt,below:6.8pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-strong,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  context {
    let f = block(width:100%,front())
    let note = block(width:100%,notes.join(linebreak()))
    if measure(f,width:170mm).height + measure(note,width:170mm).height + 28pt > 235mm {
      set page(..frame,columns:1)
      if notes.len() > 0 {footnote(numbering:_=>[],note)}
      front()
    } else {
      place(top,scope:"parent",float:true,clearance:10pt,f)
      if notes.len() > 0 {footnote(numbering:_=>[],note)}
    }
    show:oni-figures
    slot("body")
    if named and ok(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
    if ok(slot("appendix")){
    let appendix-content = slot("appendix")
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
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
    if ok(slot("bibliography")){
      heading(numbering:none)[参考文献：]
      set text(font:zh-kai)
      render-bib(slot("bibliography"),size:10.5pt,leading:6.8pt,entry-spacing:6.8pt)
    }
  }
}
