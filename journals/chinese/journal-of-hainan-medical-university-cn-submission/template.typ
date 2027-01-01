#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig],table:[Tab]),layout:p=>{
    let caption=block(width:100%,sticky:p.above,align(center,p.captions))
    let note=if p.note!=none {block(width:100%,above:3pt,align(left,p.note))}
    if p.above {
      p.words
      caption
      p.body
      note
    }else{
      p.body
      note
      caption
    }
    p.footnotes
  })
  let m(key)=meta.at(key,default:"")
  let slot(key)=slots.at(key,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let people=if named {meta.authors}else{()}
  let aff=people.map(a=>a.affiliation_list).flatten()
  let units=aff.map(a=>a.name).filter(has).dedup()
  let names(en:false)=people.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let idx=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(x=>x==n)+1))
    let cor=a.at("corresponding",default:false) or (not people.any(x=>x.at("corresponding",default:false)) and a==people.first())
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if (units.len()>1 and idx.len()>0) or cor {super([#if units.len()>1{idx.join(",")}#if cor {text("*")}])}]
  }).join(", ")
  let locations(en:false)=units.enumerate().map(((i,name))=>{
    let other=aff.find(a=>a.name==name and has(a.at("name_en",default:"")))
    [#if units.len()>1{[#(i+1). ]}#if en and other!=none {other.name_en}else{name}]
  }).join(if en {"; "}else{"；"})
  let frame=(paper:"a4",margin:(x:21mm,y:22mm),numbering:"1",number-align:bottom+center)
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(..frame,columns:2)
  set columns(gutter:5.5mm)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4.5pt,spacing:4.5pt,justify:true)
  let row(body,size:10pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:4pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:pos==left)
    align(pos,body)
  })
  let abs(en:false)={
    let labels=if en{("Objective","Methods","Results","Conclusions")}else{("目的","方法","结果","结论")}
    let parts=("objective","methods","results","conclusions").zip(labels).map(((k,l))=>{
      let c=slot("abstract-"+if en{"en-"+k}else{k})
      if has(c){[#strong(l)#h(.75em)#c]}
    }).filter(has)
    let raw=slot(if en{"abstract-en"}else{"abstract"})
    if has(raw){raw}
    if parts.len()>0{if has(raw){parbreak()};parts.join(parbreak())}
  }
  let front={
    row(meta.title,size:16pt,font:zh-strong,weight:"bold",below:10pt,sticky:true)
    if people.len()>0 {row(names(),size:11pt,font:zh-strong,sticky:true)}
    if units.len()>0 {row([（#locations()）],size:9pt)}
    if has(abs()) {row([#text(font:zh-strong,weight:"bold")[［摘要］] #abs()],size:10pt)}
    if meta.keywords_list.len()>0 {row([#text(font:zh-strong,weight:"bold")[［关键词］] #meta.keywords_list.join("；")],size:10pt)}
    if ("classification","document_code").any(k=>has(m(k))) {
      row([#if has(m("classification")) {[［中图分类号］#m("classification")]}#if has(m("document_code")) {[　［文献标识码］#m("document_code")]}],size:9pt)
    }
    if has(m("title_en")) {row(m("title_en"),font:latin-sans,weight:"bold",size:12pt,above:8pt,sticky:true)}
    if people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(names(en:true),font:latin-serif,size:10pt,sticky:true)}
    if units.len()>0 and (people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or people.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row([(#locations(en:true))],font:latin-serif,size:9pt)}
    if has(abs(en:true)) {row([#strong[[Abstract]] #abs(en:true)],font:latin-serif,size:10pt)}
    if meta.keywords_en_list.len()>0 {row([#strong[[Key words]] #meta.keywords_en_list.join("; ")],font:latin-serif,size:10pt)}
  }
  let notes={
    if named and ("funding","funding_en","author_bio","corresponding_bio","contact_phone","contact_email").any(k=>has(m(k))) {
      row(line(length:35%,stroke:.4pt),size:8.5pt)
      for (key,tag) in (("funding","［基金项目］"),("funding_en","[Fund project]"),("author_bio","［作者简介］"),("corresponding_bio","［通讯作者］"),("contact_phone","［联系电话］"),("contact_email","［联系邮箱］")) {
        if has(m(key)) {row([#tag #m(key)],size:8.5pt)}
      }
    }
  }
  let body=slot("body")
  context {
    let full=168mm
    let h=measure(front,width:full).height
    let nh=measure(notes,width:full).height
    if not has(body) {
      set page(..frame,columns:1)
      front
      notes
    }else if h+nh > 580pt {
      set page(..frame,columns:1)
      if nh>0pt and nh < 180pt {
        place(bottom,float:true,clearance:7pt,notes)
        front
      }else{
        front
        notes
      }
    }else{
      place(top,scope:"parent",float:true,clearance:7pt,front)
      if nh > 0pt {place(bottom,scope:"parent",float:true,clearance:7pt,notes)}
    }
  }
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if intro and n.first()==1 and n.len()==1 {[]}
    else {numbering("1.1.1.1",..(if intro {(n.first()-1,)+n.slice(1)}else{n}))}
  },supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):hd=>if intro and hd.body==first.body {[]}else{hd}
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:false)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  body
  if has(slot("appendix")) {
    let app-label = [附录]
    let app = slot("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  for (key,tag) in (("ethics","伦理声明"),("contributions","作者贡献声明"),("conflict","利益冲突声明")) {
    let v=m(if named{key}else{"anonymous_"+key})
    if has(v) {row([#strong[#tag：]#v],size:9pt)}
  }
  if named and has(slot("acknowledgements")) {row([（致谢：#slot("acknowledgements")）],size:9pt)}
  let has-native-line(c)=c.func()==linebreak or c.fields().at("children",default:()).any(has-native-line)
  let manual=slot("bib_manual")
  let refs=slot("bibliography")
  if has(refs) {
    row([参考文献],font:zh-strong,weight:"bold",size:10.5pt,above:6pt,sticky:true)
    let tr=(:)
    for ln in m("translated_refs").split("\n"){
      let v=ln.split("=")
      if v.len()>1 and v.first()!=""{tr.insert(v.first(),v.slice(1).join("="))}
    }
    if slots.bib_entries.len()>0 and tr.len()>0{
      render-bib(manual,size:9pt,leading:3.5pt,entry-spacing:3.5pt)
      let entries=slots.bib_entries.map(e=>{
        let v=tr.at(e.key,default:none)
        if has(v) and e.lang=="zh" and not has-native-line(e.body){e.insert("body",[#e.body#linebreak()#text(font:latin-serif,v)])}
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:9pt,leading:3.5pt,entry-spacing:3.5pt)
    }else{render-bib(refs,size:9pt,leading:3.5pt,entry-spacing:3.5pt)}
  }
}
