#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:))={
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x!=none and x!="" and x!=[]
  let blind=m("is_blind",d:false)
  let people=if blind {()}else{m("authors",d:())}
  let cn=zh-serif
  let en=latin-serif
  let hei=zh-sans
  let kai=zh-kai
  let fangsong=zh-fangsong
  let body-size=10.5pt
  let pitch=15.6pt
  let g=pitch - body-size
  let note=9pt
  let rows(k)=m(k).split("\n").map(v=>v.split("|")).filter(v=>v.len()==2 and has(v.last()))
  let val(rs,k)={let a=rs.find(r=>r.first()==k);if a==none {""}else{a.last()}}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let shared=people.map(units).flatten()
  let keys=shared.map(u=>u.name).dedup()
  let index(k)=str(keys.position(i=>i==k)+1)
  let corresponding=m("corresponding")
  let ci=people.position(a=>has(corresponding) and a.name==corresponding)
  let late-correspond=ci!=none and ci>=3
  let bios=rows("author_bios")
  let field(l,v)=if has(v) {[#l#v]}else{[]}
  let blank(n)=v(calc.max(0,calc.min(9,n))*pitch,weak:false)
  let author-line(english)=people.filter(a=>has(a.at(if english {"name_en"}else{"name"},default:""))).map(a=>{
    let nums=if keys.len()>1 {units(a).map(u=>index(u.name)).dedup()}else{()}
    let mark=if late-correspond and a.name==corresponding {"*"}else{""}
    [#a.at(if english {"name_en"}else{"name"})#if nums.len()>0 or has(mark) {super(nums.join(",")+mark)}]
  }).join(if english {[, ]}else{[，]})
  let unit-line(english)={
    let lines=keys.map(k=>{
      let name=if english{shared.filter(u=>u.name==k).map(u=>u.at("name_en",default:"")).find(has)}else{k}
      if has(name) {if keys.len()>1 {[#index(k). #name]}else{[#name]}}else{[]}
    }).filter(has)
    if lines.len()>0 {[(#lines.join(if english {[; ]}else{[；]}))]}else{[]}
  }
  let dates=(field([收稿日期：],m("received")),field([修回日期：],m("revised")),field([网络出版时间：],m("online_date"))).filter(has)
  let grant=m("funding").split("\n").filter(has)
  let late-note=if late-correspond {
    let bio=val(bios,corresponding)
    [通信作者：#corresponding#if has(bio) {[, #bio]}]
  }else{[]}
  let notes=(if dates.len()>0 {(dates.join([；　]),)}else{()})+grant+(if has(late-note) {(late-note,)}else{()})
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:2cm,top:3cm,bottom:2.6cm),columns:2,
    footer-descent:16%,footer:align(center,text(font:en,size:note,context counter(page).display("1"))))
  set columns(gutter:36.4pt)
  set text(font:cn,lang:"zh",size:body-size,top-edge:body-size,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:(amount:2em,all:true),leading:g,spacing:g,justify:true)
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(font:cn,size:note,top-edge:note,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:pitch - note,spacing:pitch - note,justify:false)
  let center-row(body,size,font,above:0pt,below:g,weight:"regular")=if has(body) {
    block(width:100%,sticky:true,above:above,below:below,{
      set par(first-line-indent:0pt,leading:calc.max(g,pitch - size),spacing:g,justify:false)
      align(center,text(font:font,size:size,top-edge:size,bottom-edge:0pt,weight:weight,body))
    })
  }
  let field-row(label,body,font:cn,size:note,lang:"zh")=if has(body) {
    block(width:100%,above:pitch - size,below:pitch - size,{
      set text(font:font,lang:lang,size:size,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:true)
      text(font:if lang=="zh" {hei}else{en},weight:"bold",label)
      body
    })
  }
  let zhkey=m("keywords_list",d:())
  let enkey=m("keywords_en_list",d:())
  let front=block(width:100%,{
    v(18pt)
    center-row(m("title"),22pt,hei,below:11pt,weight:"bold")
    if blind {blank(1+m("blind_units_zh",d:1))}
    else {
      center-row(author-line(false),14pt,fangsong,below:6pt)
      center-row(unit-line(false),body-size,kai)
    }
    field-row([摘　要：],s("abstract"))
    if zhkey.len()>0 {field-row([关键词：],zhkey.join("；"))}
    let classifications=(field([中图分类号：],m("clc")),field([文献标识码：],m("document_code"))).filter(has)
    if classifications.len()>0 {field-row([],classifications.join([　　]))}
    if not blind {field-row([DOI：],m("doi"),font:en)}
    center-row(m("title_en"),14pt,en,above:8pt,weight:"bold")
    if blind {blank(1+m("blind_units_en",d:2))}
    else{
      center-row(author-line(true),body-size,en)
      center-row(unit-line(true),body-size,en)
    }
    field-row([Abstract: ],s("abstract-en"),font:en,size:10pt,lang:"en")
    if enkey.len()>0 {field-row([Keywords: ],enkey.join("; "),font:en,size:10pt,lang:"en")}
  })
  set heading(numbering:"1.1")
  show heading:it=>context {
    let n=counter(heading).at(it.location())
    let zero=it.level==1 and it.numbering!=none and n== (1,) and it.body.has("text") and it.body.text in ("引言","绪论")
    if zero {counter(heading).update(0)}
    let printed=if it.numbering==none {[]}else if zero {[0]}else{numbering(it.numbering,..n)}
    let size=if it.level==1 {12pt}else{body-size}
    block(width:100%,above:if it.level==1 {8pt}else{g},below:g,sticky:true,{
      set par(first-line-indent:0pt,justify:false)
      text(font:hei,size:size,top-edge:size,bottom-edge:0pt,weight:"bold",
        [#printed#if printed!=[] {h(.7em)}#it.body])
    })
  }
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  let en-fig=rows("figure_titles_en")
  let en-tbl=rows("table_titles_en")
  show figure.caption:it=>context {
    let tab=it.kind==table
    let n=if it.numbering==none {" "}else{str(it.counter.get().first())}
    let show-num=if it.supplement in ([附图],[附表]) {"A"+n}else{n}
    let plain=val(if tab {en-tbl}else{en-fig},show-num)
    block(width:100%,sticky:tab,align(center,{
      set par(first-line-indent:0pt,leading:pitch - note,spacing:pitch - note,justify:false)
      set text(font:hei,size:note,top-edge:note,bottom-edge:0pt,weight:"bold")
      [#it.supplement#h(.3em)#show-num#h(.55em)#it.body]
      if has(plain) {linebreak();text(font:en,[#(if tab {[Tab. ]}else{[Fig. ]})#show-num #plain])}
    }))
  }
  set figure(gap:5pt)
  show figure.where(kind:image):set block(above:pitch,below:pitch)
  show figure.where(kind:image):it=>context {
    if it.placement!=none {set place(clearance:calc.max(pitch.to-absolute(),place.clearance.to-absolute()));it}else{it}
  }
  set table(stroke:none,inset:(x:3.5pt,y:2.7pt),align:center+horizon)
  show table:it=>{
    let first=it.children.first(default:none)
    if first!=none and first.func()==table.header and not it.children.any(c=>c.func() in (table.hline,table.vline)){
      let args=it.fields()
      let body=args.remove("children")
      table(..args,table.header(table.hline(stroke:.75pt),..first.children,table.hline(stroke:.45pt),
        repeat:first.at("repeat",default:true)),..body.slice(1),table.hline(stroke:.75pt))
    }else{it}
  }
  show table:set text(font:cn,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  let first-note()={
    let fn=if blind {footnote(numbering:(_)=>[],blank(m("blind_note_rows",d:2)))}
      else if notes.len()>0 {footnote(numbering:(_)=>[],notes.join(linebreak()))}else{[]}
    if has(fn) {block(above:0pt,below:0pt,fn)}
  }
  let article(with-note:true)={
    if with-note {first-note()}
    counter(footnote).update(0)
    s("body")
    let refs=slots.at("bib_entries",default:())
    if refs.len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
      block(sticky:true,above:8pt,below:g,text(font:hei,size:note,weight:"bold",[参考文献]))
      set text(font:cn,size:note,top-edge:note,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:1.75em,leading:pitch - note,spacing:pitch - note,justify:false)
      let versions=rows("reference_text_en")
      let primary=rows("reference_text_primary")
      {slots.at("bib_manual", default: none)}
      for (i,e) in refs.enumerate() {
        let n=str(i+1)
        let dual=if e.lang=="zh" {val(versions,n)}else{""}
        let exact=val(primary,n)
        let body=if has(exact) {exact}else{e.body}
        [#e.label#h(.55em)#body#if has(dual) {linebreak();text(font:en,dual)}#if e.target!=none {label(e.target)}]
        parbreak()
      }
    }
    if not blind {
      let shown=people.slice(0,calc.min(3,people.len())).enumerate().map(((i,a))=>{
        let b=val(bios,a.name)
        if has(b) {[#strong(a.name) #b#if i>0 and i==ci {[（通信作者）]}]}else{[]}
      }).filter(has)
      if shown.len()>0 {
        block(sticky:true,above:8pt,below:g,text(font:hei,size:note,weight:"bold",[作者简介]))
        set text(font:cn,size:note,top-edge:note,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:pitch - note,spacing:pitch - note,justify:false)
        shown.join(parbreak())
      }
    }
  }
  context {
    if measure(front,width:17cm).height + 60pt < 23cm {
      place(top,scope:"parent",float:true,clearance:8pt,front)
      article()
    }else{
      set page(columns:1)
      first-note()
      front
      set page(columns:2)
      article(with-note:false)
    }
  }
  let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
    counter(heading).update(0)
    set heading(supplement: lab, numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { lab + " " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    show heading.where(level: 1): h => if heading-style == none { h } else { context {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      heading-style(if n == [] { h.body } else { [#n #h.body] })
    }}
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
      flow(content)
    }
    if cuts.len() == 0 {
      heading(numbering: none)[#lab A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if has(s("appendix")) {
    set page(columns:1)
    show figure.where(kind:image):set figure(supplement:[附图])
    show figure.where(kind:table):set figure(supplement:[附表])
    render-appendix(s("appendix"),heading-style:v=>center-row(v,12pt,hei,below:12pt,weight:"bold"))
  }
}
