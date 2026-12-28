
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
  let m(key,default:"")=meta.at(key,default:default)
  let s(key)=slots.at(key,default:[])
  let has(x)=x!=none and x!="" and x!=[]
  let blind=m("is_blind",default:false)
  let people=if blind {()} else {m("authors",default:())}
  let units(a)=a.at("affiliation_list",default:()).filter(x=>has(x.name))
  let shared=people.map(units).flatten()
  let keys=shared.map(x=>x.name).dedup()
  let number(k)=str(keys.position(x=>x==k)+1)
  let (serif,latin)=(zh-serif,latin-serif)
  let hei=zh-sans
  let (body-size,pitch)=(10.5pt,15.6pt)
  let rows(key)=m(key).split("\n").map(row=>row.split("|")).filter(row=>row.len()==2 and has(row.last()))
  let row-value(items,key)={
    let hit=items.find(v=>v.first()==key)
    if hit==none {""} else {hit.last()}
  }
  let authors(english)={
    let attr=if english {"name_en"} else {"name"}
    let names=people.filter(a=>has(a.at(attr,default:""))).map(a=>{
      let nums=units(a).map(u=>number(u.name)).dedup()
      let correspond=has(m("corresponding")) and a.name==m("corresponding")
      let mark=(if keys.len()>1 {nums.join(",")} else {""})+if correspond {"*"} else {""}
      [#a.at(attr)#if has(mark) {super(mark)}]
    })
    if english and names.len()>1 {names.slice(0,-1).join([, ])+[ and ]+names.last()} else {names.join([，])}
  }
  let affils(english)={
    let vals=keys.map(k=>{
      let value=if english {shared.filter(u=>u.name==k).map(u=>u.at("name_en",default:"")).find(has)} else {k}
      if has(value) {if keys.len()>1 {[#number(k). #value]} else {value}} else {[]}
    }).filter(has)
    if vals.len()>0 {[(#vals.join(if english {[; ]} else {[；]}))]} else {[]}
  }
  let tagged(k,v)=if has(v) {[#text(k,font:hei,weight:"bold")#v]} else {[]}
  let date=tagged([收稿日期：],m("received"))
  let fund=tagged([基金项目：],m("funding"))
  let journal=[电 子 科 技 大 学 学 报]
  let part(k,a,b)=if has(m(k)) {[#a#m(k)#b]} else {[]}
  let short-name=if people.len()>0 {
    [#people.first().name#if people.len()>1 {[，等]}：]
  } else {[]}
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:53.85pt,top:68.05pt,bottom:81.95pt),columns:2,header-ascent:14%,footer-descent:18%,
    header:context {
      let pn=counter(page).get().first()
      set par(first-line-indent:0pt,leading:2pt,spacing:0pt,justify:false)
      set text(font:serif,size:9pt)
      if pn==1 {
        move(dy:16.7pt,{
          grid(columns:(.83fr,4fr,.83fr),align:(left,center,right),
            [#part("issue_volume",[第],[卷]) #part("issue_number",[第],[期])],
            text(size:12pt,journal),
            [#part("issue_volume",[Vol. ],[]) #part("issue_number",[No. ],[])])
          v(3.4pt)
          grid(columns:(.83fr,4fr,.83fr),align:(left,center,right),
            [#part("issue_year",[],[ 年]) #part("issue_month",[],[ 月])],
            text(font:latin,size:9pt,[Journal of University of Electronic Science and Technology of China]),
            m("issue_date_en"))
          v(7.6pt)
          line(length:100%,stroke:.5pt)
          v(1pt)
          line(length:100%,stroke:.5pt)
        })
      } else {
        let even=calc.rem(pn,2)==0
        grid(columns:(.8fr,4.6fr,.8fr),align:(left,center,right),
          if even {str(pn)} else {part("issue_number",[第],[期])},
          if even {text(size:12pt,journal)} else {[#short-name#m("title")]},
          if even {part("issue_volume",[第],[卷])} else {str(pn)})
        v(2pt)
        line(length:100%,stroke:.75pt)
      }
    })
  set columns(gutter:21.2pt)
  set text(font:serif,lang:"zh",size:body-size,top-edge:body-size,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:(amount:2em,all:true),leading:pitch - body-size,spacing:pitch - body-size,justify:true)
  show raw.where(block:true):oni-raw-block
  let center-row(content,size,font,above:0pt,after:0pt,bold:false,step:16.55pt)=if has(content) {
    block(width:100%,sticky:true,above:above,below:after,{
      set par(first-line-indent:0pt,leading:calc.max(2pt,step - size),spacing:0pt,justify:false)
      align(center,text(content,font:font,size:size,top-edge:size,bottom-edge:0pt,weight:if bold {"bold"} else {"regular"}))
    })
  }
  let field(title,value,english:false,pitch:12pt)=if has(value) {
    let fs=if english {10.5pt} else {9pt}
    block(width:100%,above:0pt,below:0pt,{
      set text(font:if english {latin} else {zh-kai},size:fs,top-edge:fs,bottom-edge:0pt,lang:if english {"en"} else {"zh"})
      set par(first-line-indent:(amount:2em,all:true),leading:pitch - fs,spacing:pitch - fs,justify:true)
      if english {strong(title)} else {text(title,font:hei,weight:"bold")}
      h(.55em)
      value
    })
  }
  let zn=m("keywords_list",default:())
  let en=m("keywords_en_list",default:())
  let front=block(width:100%,{
    v(28.8pt)
    center-row(m("title"),18pt,hei,bold:true,after:27.5pt,step:23pt)
    if not blind {
      center-row(authors(false),14pt,zh-fangsong,above:7pt,after:13pt,step:16.5pt)
      center-row(affils(false),7.5pt,serif,step:16.5pt,after:20.4pt)
    }
    field([摘要],s("abstract"),pitch:13pt)
    if zn.len()>0 {field([关键词],zn.join("；"))}
    let classes=(tagged([中图分类号　],m("clc")),tagged([文献标识码　],m("document_code"))).filter(has)
    if classes.len()>0 {field([],classes.join([　　]))}
    center-row(m("title_en"),16pt,latin,bold:true,above:12pt,after:7pt,step:17pt)
    if not blind {
      center-row(authors(true),10.5pt,latin,above:5pt,after:3pt,step:13pt)
      center-row(affils(true),7.5pt,latin,step:14pt,after:10pt)
    }
    field([Abstract],s("abstract-en"),english:true,pitch:13.5pt)
    if en.len()>0 {field([Key words],en.join("; "),english:true,pitch:13.5pt)}
  })
  set heading(numbering:"1.1")
  show heading:it=>context {
    let counter-value=counter(heading).at(it.location())
    let intro=it.level==1 and counter-value==(1,) and it.body.has("text") and it.body.text in ("引言","绪论")
    if intro {
      counter(heading).update(0)
    }
    else {
      let printed=if it.numbering==none {[]} else {numbering(it.numbering,..counter-value)}
      let size=if it.level==1 {14pt} else {10.5pt}
      block(width:100%,sticky:true,above:6pt,below:6pt,{
        set par(first-line-indent:0pt,justify:false)
        text(font:hei,size:size,weight:"bold",top-edge:size,bottom-edge:0pt,[#printed#if has(printed) {h(.7em)}#it.body])
      })
    }
  }
  set math.equation(numbering:"(1)")
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  let (figures-en,tables-en)=(rows("figure_titles_en"),rows("table_titles_en"))
  show figure.caption:it=>context {
    let tab=it.kind==table
    let n=if it.numbering==none {""} else {str(numbering(it.numbering,..it.counter.get()))}
    let english=row-value(if tab {tables-en} else {figures-en},n)
    block(width:100%,sticky:tab,align(center,{
      set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
      text(font:hei,size:9pt,weight:"bold",[#it.supplement#if has(n) {h(.26em);n}#h(.55em)#it.body])
      if has(english) {linebreak();text(font:latin,size:9pt,[#(if tab {"Tab."} else {"Fig."}) #n #english])}
    }))
  }
  set figure(gap:5pt)
  show figure.where(kind:image):set block(above:pitch,below:pitch)
  show figure.where(kind:image):it=>context {
    if it.placement!=none {
      set place(clearance:calc.max(pitch,place.clearance.to-absolute()))
      it
    } else {it}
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
  show table:set text(font:latin+serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  let article()={
    s("body")
    if not blind and has(s("acknowledgements")) {
      block(above:15.6pt,[#text(font:hei,weight:"bold",[致谢：])#s("acknowledgements")])
    }
    let bib=slots.at("bib_entries",default:())
    if bib.len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
      block(sticky:true,above:15.6pt,below:9pt,align(center,text(font:hei,size:10.5pt,weight:"bold",[参 考 文 献])))
      set text(font:zh-kai,size:9pt,top-edge:9pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:18pt,leading:6.6pt,spacing:6.6pt,justify:true)
      let counterparts=rows("references_en")
      {slots.at("bib_manual", default: none)}; for (i,e) in bib.enumerate() {
        [#e.label#h(.55em)#e.body#if e.target!=none {label(e.target)}]
        let translation=if e.lang.starts-with("zh") {row-value(counterparts,str(i+1))} else {""}
        if has(translation) {linebreak();text(font:latin,translation)}
        parbreak()
      }
    }
    if has(s("appendix")) {render-appendix(s("appendix"))}
  }
  show footnote.entry:set text(font:serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  let administrative-foot()=if not blind {
    let person=people.first(default:none)
    let match=m("corresponding")
    let corr=people.find(a=>has(match) and a.name==match)
    let author-note=if person!=none and has(m("first_bio")) {
      [#strong[作者简介：]#person.name，#m("first_bio")]
    } else {[]}
    let corr-note=if corr!=none and has(corr.at("email",default:"")) {
      [#strong[#text("*")通信作者E-mail：]#corr.email]
    } else {[]}
    let notes=(date,fund,author-note,corr-note).filter(has)
    if notes.len()>0 {
      block(above:0pt,below:0pt,footnote(numbering:(_)=>[],notes.join(linebreak())))
      counter(footnote).update(0)
    }
  }
  context {
    if measure(front,width:172mm).height < 22.5cm {
      place(top,scope:"parent",float:true,clearance:14pt,front)
      administrative-foot(); article()
    } else {
      set page(columns:1)
      administrative-foot(); front
      set page(columns:2)
      article()
    }
  }
}
