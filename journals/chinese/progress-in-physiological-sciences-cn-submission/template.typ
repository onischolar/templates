#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let meta = if meta.is_blind { meta + (ai_statement: meta.at("ai_statement_blind", default: "")) } else { meta }
  show:oni-academic-defaults
  show:oni-figures.with(layout:parts=>{
    let captions=block(width:100%,sticky:parts.above,align(center,[#parts.words#parts.captions]))
    if parts.above{captions;parts.body}else{parts.body;captions}
    if parts.note!=none{block(width:100%,above:4pt,align(left,parts.note))}
    parts.footnotes
  })
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let scale=if p("line_spacing")=="2"{2}else{1.5}
  let pitch=13.8pt*scale
  let authors=if meta.is_blind{()}else{meta.authors}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).filter(has).dedup()
  let number(u)=str(units.position(v=>v==u)+1)
  let eng(u)=all-units.find(v=>v.name==u and has(v.at("name_en",default:"")))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or eng(u)!=none)).dedup().map(number)
    let mark=if a.at("corresponding",default:false){("△",)}else{()}
    if has(n){
      [#n#if (units.len()>1 and ids.len()>0) or mark.len()>0{super(((if units.len()>1{ids}else{()})+mark).join(","))}]
    }
  }).filter(has).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let known=units.filter(u=>not en or eng(u)!=none)
    let rows=known.map(u=>[
      #if units.len()>1{[#number(u) ]}
      #if en{eng(u).name_en}else{u}
    ])
    if rows.len()>0{[(#rows.join("; "))]}
  }
  let first=authors.at(0,default:none)
  let first-mail=if first==none{""}else{first.at("email",default:"")}
  let contact-mails=authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:pitch - 12pt,spacing:pitch - 12pt,justify:false)
  let row(c,size:12pt,font:zh-serif,bold:false,a:left,sticky:false)=if has(c){
    block(width:100%,sticky:sticky,above:pitch - 12pt,below:pitch - 12pt,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:size*(1.15*scale - 1),spacing:size*(1.15*scale - 1),justify:false)
      align(a,c)
    })
  }
  if not meta.is_blind{
    if has(p("funding")){row([#strong[基金项目：]#p("funding")])}
    if has(p("author_bio")) or has(first-mail){row([#strong[第一作者：]#p("author_bio")#if has(first-mail){[ E-mail: #first-mail]}])}
    if has(p("correspondence")) or contact-mails.len()>0{
      row([#strong[△通信作者：]#p("correspondence")#if contact-mails.len()>0{[ E-mail: #contact-mails.join("; ")]}])
    }
  }
  if has(p("ai_statement")){row([#strong[关于是否使用人工智能技术处理本文的作者声明：]#p("ai_statement")])}
  row(meta.title,size:16pt,bold:true,a:center,sticky:true)
  row(names(),a:center,sticky:true)
  row(addresses(),a:center,sticky:true)
  if has(s("abstract")){row([#strong[摘要]#h(1em)#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词]#h(1em)#meta.keywords_list.join("；")])}
  if has(p("clc")){row([#strong[中图分类号]#h(1em)#p("clc")])}
  row(p("title_en"),font:latin-serif,size:16pt,bold:true,a:center,sticky:true)
  row(names(en:true),font:latin-serif,a:center,sticky:true)
  row(addresses(en:true),font:latin-serif,a:center,sticky:true)
  if has(s("abstract-en")){row([#strong[Abstract]#h(1em)#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words]#h(1em)#meta.keywords_en_list.join("; ")],font:latin-serif)}
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.first())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  })
  show heading:set par(first-line-indent:0pt,leading:pitch - 12pt,spacing:pitch - 12pt,justify:false)
  show heading:set block(above:pitch - 12pt,below:pitch - 12pt,sticky:true)
  show heading.where(level:1):set text(font:zh-serif,size:14pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-serif,size:12pt)
  show heading.where(level:3):set text(font:zh-serif,size:12pt)
  show heading:it=>block(width:100%,sticky:true,inset:(left:2em),[
    #if it.numbering!=none{counter(heading).display(it.numbering);h(.35em)}
    #it.body
  ])
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:pitch - 12pt,below:pitch - 12pt)
  show figure.caption:set text(font:zh-serif,size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:pitch - 12pt,spacing:pitch - 12pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:pitch - 12pt,spacing:pitch - 12pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
  if has(s("bib_manual")) or has(s("bibliography")){
    row([参考文献],bold:true,sticky:true)
    if has(s("bib_manual")){s("bib_manual")}
    let entries=slots.at("bib_entries",default:())
    if entries.len()>0{
      let bare=entries.enumerate().map(((i,e))=>(..e,label:[#(i+1)]))
      render-bib(oni-bib-default(mode:"hanging",entries:bare),size:12pt,leading:pitch - 12pt,hanging-indent:1em)
    }
  }
  if has(s("appendix")){
    let app-label = [附录]
    let app = s("appendix")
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
}
