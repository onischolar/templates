#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:),slots: (:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x!=none and x!="" and x!=[]
  let blind=m("is_blind",d:false)
  let people=if blind {()} else {m("authors",d:())}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let all-units=people.map(units).flatten()
  let keys=all-units.map(u=>u.name).dedup()
  let n(k)=str(keys.position(u=>u==k)+1)
  let names(en)={
    let attr=if en {"name_en"} else {"name"}
    people.filter(a=>has(a.at(attr,default:""))).map(a=>{
      let ids=units(a).map(u=>n(u.name)).dedup()
      [#a.at(attr)#if not en and ids.len()>0 {super(ids.join(","))}]
    }).join(if en {[, ]} else {h(1em)})
  }
  let affiliations(en)=keys.map(k=>{
    let v=if en {all-units.filter(u=>u.name==k).map(u=>u.at("name_en",default:"")).find(has)} else {k}
    if has(v) {[#n(k). #v]} else {[]}
  }).filter(has).join(if en {[; ]} else {[；]})
  let (serif,latin,hei)=(zh-serif,latin-serif,zh-sans)
  let tagged(k,v)=if has(v) {[#strong(k)#v]} else {[]}
  let funds=if not blind {m("funding")} else {""}
  let rows(k)=m(k).split("\n").map(row=>row.split("|")).filter(row=>row.len()==2 and has(row.last()))
  let lookup(entries,id)={
    let item=entries.find(v=>v.first()==id)
    if item==none {""} else {item.last()}
  }
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:56.7pt,y:70.9pt),columns:2,footer-descent:0%,
    header-ascent:11%,header:line(length:100%,stroke:.75pt))
  show footnote.entry:set text(font:serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:0pt,justify:false)
  set columns(gutter:21.2pt)
  set text(font:serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:(amount:2em,all:true),leading:9.4pt,spacing:9.4pt,justify:true)
  show raw.where(block:true):oni-raw-block
  let title-data=block(width:100%,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    v(35.4pt)
    align(center,text([#m("title")#if has(funds) {super("*")}],font:hei,size:22pt,top-edge:22pt,bottom-edge:0pt))
    if not blind and names(false)!=[] {
      v(40.3pt)
      align(center,text(names(false),font:zh-kai,size:14pt,top-edge:14pt,bottom-edge:0pt))
    }
    if not blind and has(affiliations(false)) {
      v(27.8pt)
      align(center,text([（#affiliations(false)）],font:serif,size:9pt,top-edge:9pt,bottom-edge:0pt))
    }
  })
  place(top,scope:"parent",float:true,clearance:22.9pt,title-data)
  if has(funds) {
    footnote(numbering:n=>[], [\* #funds])
    counter(footnote).update(0)
  }
  let field(title,body,en:false,size:9pt,bold:false,above:0pt,after:0pt)=if has(body) {
    block(width:100%,above:above,below:after,{
      set text(font:if en {latin} else {hei},size:size,top-edge:size,bottom-edge:0pt,
        weight:if bold {"bold"} else {"regular"},lang:if en {"en"} else {"zh"})
      set par(first-line-indent:0pt,leading:19.7pt - size,spacing:19.7pt - size,justify:false)
      if has(title) {strong(title);h(.4em)}
      body
    })
  }
  let structure(en)={
    let prefix=if en {"en_"} else {"zh_"}
    let labels=if en {("[Objective]","[Method]","[Result & Conclusion]")} else {("[目的]","[方法]","[结果及结论]")}
    let v=("objective","method","result").map(k=>m(prefix+k))
    labels.zip(v).filter(pair=>has(pair.last())).map(((label,value))=>[#strong(label)#value]).join([ ])
  }
  let zh=s("abstract")
  let en=s("abstract-en")
  field([摘　要],if has(zh) {zh} else {structure(false)})
  let zhkw=m("keywords_list",d:())
  if zhkw.len()>0 {field([关键词],zhkw.join("；"),above:7.8pt)}
  field([中图分类号],m("clc"))
  if not blind {field([DOI:],m("doi"))}
  field([],m("title_en"),en:true,size:12pt,bold:true,above:23.4pt,after:4pt)
  if not blind {
    field([],names(true),en:true,size:10.5pt,bold:true,after:4pt)
    if has(affiliations(true)) {field([],[(#affiliations(true))],en:true,after:4pt)}
  }
  field([Abstract],if has(en) {en} else {structure(true)},en:true)
  let enkw=m("keywords_en_list",d:())
  if enkw.len()>0 {field([Key words],enkw.join("; "),en:true,after:9.4pt)}
  set heading(numbering:"1.1")
  show heading:it=>context {
    let ct=counter(heading).at(it.location())
    let intro=it.level==1 and ct==(1,) and it.body.has("text") and it.body.text in ("引言","绪论","序言")
    let num=if intro {[0]} else if it.numbering==none {[]} else {numbering(it.numbering,..ct)}
    let sz=if it.level==1 {14pt} else {10.5pt}
    let font=if it.level<=2 {hei} else if it.level==3 {zh-kai} else {serif}
    block(width:100%,sticky:true,above:7.8pt,below:7.8pt,{
      set par(first-line-indent:0pt,justify:false)
      text(font:font,size:sz,top-edge:sz,bottom-edge:0pt,[#num#if has(num) {h(.7em)}#it.body])
    })
    if intro {counter(heading).update(0)}
  }
  set math.equation(numbering:"(1)")
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:it=>context {
    let tab=it.kind==table
    let num=if it.numbering==none {[]} else {numbering(it.numbering,..it.counter.get())}
    block(width:100%,sticky:tab,align(center,{
      set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
      text(font:if tab {hei} else {serif},size:9pt,[#it.supplement#if has(num) {h(.3em);num}#h(.55em)#it.body])
    }))
  }
  set figure(gap:5pt)
  show figure.where(kind:image): set block(above:19.9pt,below:19.9pt)
  show figure.where(kind:image): set place(clearance:19.9pt)
  set table(stroke:none,inset:(x:3pt,y:3pt),align:center+horizon)
  show table:set text(font:serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  s("body")
  if not blind and has(s("acknowledgements")) {
    block(above:15.6pt,[#strong[致谢：]#s("acknowledgements")])
  }
  let bib=slots.at("bib_entries",default:())
  let counterpart=rows("references_en")
  if bib.len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    block(sticky:true,above:15.6pt,below:9pt,text(font:hei,size:14pt,[参考文献]))
    set text(font:serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,hanging-indent:16pt,leading:6pt,spacing:6pt,justify:false)
    {slots.at("bib_manual",default:none)}
    for (i,e) in bib.enumerate() {
      [#e.label#h(.5em)#if e.target!=none {label(e.target)}#e.body]
      let en=if e.lang.starts-with("zh") {lookup(counterpart,str(i+1))} else {""}
      if has(en) {linebreak();text(font:latin,en)}
      parbreak()
    }
  }
  let info(a,k,role)=if a!=none and (has(m(k)) or has(a.at("email",default:""))) {
    [#role#a.name#if has(m(k)) {[，#m(k)]}#if has(a.at("email",default:"")) {[，#a.email]}]
  } else {[]}
  if not blind {
    let first=people.first(default:none)
    let corr=people.find(a=>has(m("corresponding")) and a.name==m("corresponding"))
    let dates=(tagged([收稿日期：],m("received")),tagged([修回日期：],m("revised")),tagged([出版日期：],m("published"))).filter(has)
    let dates-en=(tagged([Received: ],m("received")),tagged([Revised: ],m("revised")),tagged([Published: ],m("published"))).filter(has)
    let tail=(dates.join([　]),dates-en.join([　]),info(first,"first_role",[第一作者：]),
      info(corr,"corresponding_role",[通信作者：]),m("open_access_notice")).filter(has)
    if tail.len()>0 {
      block(above:12pt,{
        set text(font:serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
        tail.join(linebreak())
      })
    }
  }
  if has(s("appendix")) {render-appendix(s("appendix"))}
}
