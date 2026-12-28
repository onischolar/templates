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
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }
  let m(key,default:"")=meta.at(key,default:default)
  let s(key)=slots.at(key,default:[])
  let has(x)=x!=none and x!="" and x!=[]
  let blind=m("is_blind",default:false)
  let people=if blind {()} else {m("authors",default:())}
  let units(a)=a.at("affiliation_list",default:()).filter(x=>has(x.name))
  let shared=people.map(units).flatten()
  let keys=shared.map(x=>x.name).dedup()
  let number(k)=str(keys.position(x=>x==k)+1)
  let body-size=10.5pt
  let note=9pt
  let pitch=19.3pt
  let foot-pitch=16.55pt
  let margin=(x:21mm,top:23mm,bottom:21mm)
  let rows(key)=m(key).split("\n").map(row=>row.split("|")).filter(row=>row.len()==2 and has(row.last()))
  let row-value(items,key)={
    let hit=items.find(v=>v.first()==key)
    if hit==none {""} else {hit.last()}
  }
  let authors(english)={
    let attr=if english {"name_en"} else {"name"}
    people.filter(a=>has(a.at(attr,default:""))).map(a=>{
      let nums=units(a).map(u=>number(u.name)).dedup()
      [#a.at(attr)#if nums.len()>0 {super(nums.join(","))}]
    }).join(if english {[, ]} else {[，]})
  }
  let affils(english)={
    let vals=keys.map(k=>{
      let value=if english {shared.filter(u=>u.name==k).map(u=>u.at("name_en",default:"")).find(has)} else {k}
      if has(value) {[#number(k). #value]} else {[]}
    }).filter(has)
    if vals.len()>0 {[(#vals.join(if english {[; ]} else {[；]}))]} else {[]}
  }
  let tagged(k,v)=if has(v) {[#strong(k)#v]} else {[]}
  let date=(tagged([收稿日期：],m("received")),tagged([修订日期：],m("revised"))).filter(has).join([；])
  let fund=tagged([基金项目：],m("funding"))
  let journal=[振　动　工　程　学　报]
  let short-name=if people.len()>0 {
    [#people.first().name#if people.len()>1 {[，等]}：]
  } else {[]}
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"a4",margin:margin,columns:2,header-ascent:10.5%,footer-descent:20%,
    header:context {
      let page-number=counter(page).get().first()
      let head()={
        set par(first-line-indent:0pt,leading:if page-number==1 {5pt} else {2pt},spacing:0pt,justify:false)
        if page-number==1 {
          align(center,{
            text(font:zh-serif,size:12pt,journal)
            linebreak()
            text(font:latin-serif,size:10.5pt,[Journal of Vibration Engineering])
          })
        } else {
          align(center,text(font:zh-serif,size:8.5pt,if calc.rem(page-number,2)==0 {journal} else {[#short-name#m("title")]}))
        }
        v(2pt)
        line(length:100%,stroke:.45pt)
        v(1.2pt)
        line(length:100%,stroke:.35pt)
      }
      if page-number==1 {move(dy:22pt,head())} else {head()}
    },
    footer:context {
      if counter(page).get().first()==1 and not blind and (has(date) or has(fund)) {
        set text(font:zh-serif,size:note,top-edge:note,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:foot-pitch - note,spacing:foot-pitch - note,justify:false)
        if has(date) {date;linebreak()}
        if has(fund) {fund}
      }
    })
  set columns(gutter:21.25pt)
  set text(font:zh-serif,lang:"zh",size:body-size,top-edge:body-size,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:(amount:2em,all:true),leading:pitch - body-size,spacing:pitch - body-size,justify:true)
  show raw.where(block:true):oni-raw-block
  let center-row(content,size,font,above:0pt,after:0pt,bold:false,step:16.55pt)=if has(content) {
    block(width:100%,sticky:true,above:above,below:after,{
      set par(first-line-indent:0pt,leading:calc.max(2pt,step - size),spacing:0pt,justify:false)
      align(center,text(content,font:font,size:size,top-edge:size,bottom-edge:0pt,weight:if bold {"bold"} else {"regular"}))
    })
  }
  let field(title,value,english:false,hanging:0pt)=if has(value) {
    block(width:100%,above:7.55pt,below:0pt,{
      set text(font:if english {latin-serif} else {zh-serif},size:note,top-edge:note,bottom-edge:0pt,lang:if english {"en"} else {"zh"})
      set par(first-line-indent:0pt,hanging-indent:hanging,leading:7.55pt,spacing:7.55pt,justify:true)
      strong(title)
      value
    })
  }
  let zn=m("keywords_list",default:())
  let en=m("keywords_en_list",default:())
  let front=block(width:100%,{
    v(40pt)
    center-row(m("title"),22pt,zh-sans,bold:true,after:11pt,step:29pt)
    if not blind {
      center-row(authors(false),14pt,zh-fangsong,above:8pt,after:10pt)
      center-row(affils(false),9pt,zh-serif,step:24.8pt,after:12pt)
    }
    field([摘要：],s("abstract"))
    if zn.len()>0 {field([关键词：],zn.join("；"))}
    let classes=(tagged([中图分类号：],m("clc")),tagged([文献标志码：],m("document_code")),if not blind {tagged([DOI: ],m("doi"))} else {[]}).filter(has)
    if classes.len()>0 {field([],classes.join([　　　　]))}
    center-row(m("title_en"),14pt,latin-serif,bold:true,above:12pt,after:13pt,step:17pt)
    if not blind {
      center-row(authors(true),10.5pt,latin-serif,above:8pt,after:9pt)
      center-row(affils(true),9pt,latin-serif,step:16.55pt,after:14pt)
    }
    field([Abstract: ],s("abstract-en"),english:true,hanging:40.65pt)
    if en.len()>0 {field([Keywords: ],en.join("; "),english:true)}
  })
  set heading(numbering:"1.1")
  show heading:it=>context {
    let counter-value=counter(heading).at(it.location())
    let intro=it.level==1 and counter-value==(1,) and it.body.has("text") and it.body.text in ("引言","绪论")
    if intro {counter(heading).update(0)}
    else {
      let printed=if it.numbering==none {[]} else {numbering(it.numbering,..counter-value)}
      let size=if it.level==1 {12pt} else {10.5pt}
      block(width:100%,sticky:true,above:7.8pt,below:7.8pt,{
        set par(first-line-indent:0pt,justify:false)
        text(font:zh-sans,size:size,weight:"bold",top-edge:size,bottom-edge:0pt,[#printed#if has(printed) {h(.7em)}#it.body])
      })
    }
  }
  set math.equation(numbering:"(1)")
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  let figures-en=rows("figure_titles_en")
  let tables-en=rows("table_titles_en")
  show figure.caption:it=>context {
    let tab=it.kind==table
    let n=if it.numbering==none {""} else {str(numbering(it.numbering,..it.counter.get()))}
    let english=row-value(if tab {tables-en} else {figures-en},n)
    block(width:100%,sticky:tab,align(center,{
      set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
      text(font:zh-sans,size:9pt,weight:"bold",[#it.supplement#if has(n) {h(.26em);n}#h(.55em)#it.body])
      if has(english) {linebreak();text(font:latin-serif,size:9pt,weight:"bold",[#(if tab {"Tab."} else {"Fig."})#n #english])}
    }))
  }
  set figure(gap:5pt)
  show figure.where(kind:image,placement:none):set block(above:pitch,below:pitch)
  show figure.where(kind:image):it=>context{
    if it.placement!=none{set place(clearance:calc.max((pitch).to-absolute(),place.clearance.to-absolute()));it}else{it}
  }
  set table(stroke:none,inset:(x:3.5pt,y:2.7pt),align:center+horizon)
  show table:it=>{
    let head=it.children.first(default:none)
    if head!=none and head.func()==table.header and not it.children.any(c=>c.func() in (table.hline,table.vline)) {
      let args=it.fields()
      let body=args.remove("children")
      table(..args,table.header(table.hline(stroke:.75pt),..head.children,table.hline(stroke:.45pt),
        repeat:head.at("repeat",default:true)),..body.slice(1),table.hline(stroke:.75pt))
    } else {it}
  }
  show table:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  let article()={
    s("body")
    if not blind and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
    let bib=slots.at("bib_entries",default:())
    if bib.len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
      block(sticky:true,above:15.6pt,below:9pt,text(font:zh-sans,size:9pt,weight:"bold",[参考文献]))
      set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:18pt,leading:7.55pt,spacing:7.55pt,justify:true)
      let counterparts=rows("references_en")
      {slots.at("bib_manual", default: none)}
      for (i,e) in bib.enumerate() {
        [#e.label#h(.55em)#e.body#if e.target!=none {label(e.target)}]
        let translation=if e.lang=="zh" {row-value(counterparts,str(i+1))} else {""}
        if has(translation) {linebreak();text(font:latin-serif,translation)}
        parbreak()
      }
    }
    if not blind and people.len()>0 {
      let person=people.first()
      let cn=m("corresponding")
      let corr=people.find(a=>has(cn) and a.name==cn)
      let first-show=(corr==none or corr!=person) and has(m("first_bio"))
      let corr-show=corr!=none and (has(m("corresponding_bio")) or has(corr.at("email",default:"")) or (corr==person and has(m("first_bio"))))
      let bio(a,body,role)=block(width:100%,above:3pt,below:3pt,{
        set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
        set par(first-line-indent:0pt,hanging-indent:45.2pt,leading:7.55pt,spacing:7.55pt,justify:false)
        [#strong(role)#a.name#body]
        let email=a.at("email",default:"")
        if has(email) {linebreak();[E-mail：#email]}
      })
      if first-show or corr-show {
        block(sticky:true,above:9pt,below:4pt,line(length:23%,stroke:.45pt))
        if first-show {bio(person,m("first_bio"),[第一作者：])}
        if corr-show {bio(corr,m("corresponding_bio",default:if corr==person {m("first_bio")} else {""}),[通信作者：])}
      }
    }
  }
  context {
    if measure(front,width:168mm).height < 23cm {
      place(top,scope:"parent",float:true,clearance:14pt,front)
      article()
    } else {
      set page(columns:1)
      front
      set page(columns:2)
      article()
    }
  }
  if has(s("appendix")) {render-appendix(s("appendix"))}
}
