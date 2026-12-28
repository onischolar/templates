#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:),slots: (:))={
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
  let (body-size,pitch)=(10.5pt,31.2pt)
  let authors(english)={
    let attr=if english {"name_en"} else {"name"}
    let names=people.filter(a=>has(a.at(attr,default:""))).map(a=>{
      let nums=units(a).map(u=>number(u.name)).dedup()
      let correspond=has(m("corresponding")) and a.name==m("corresponding")
      let mark=nums.join(",")+if correspond {"*"} else {""}
      [#a.at(attr)#if has(mark) {super(mark)}]
    })
    names.join(if english {[, ]} else {[，]})
  }
  let affils(english)={
    let vals=keys.map(k=>{
      let value=if english {shared.filter(u=>u.name==k).map(u=>u.at("name_en",default:"")).find(has)} else {k}
      if has(value) {[#number(k). #value]} else {[]}
    }).filter(has)
    if vals.len()>0 {[(#vals.join(if english {[; ]} else {[；]}))]} else {[]}
  }
  let tagged(k,v)=if has(v) {[#text(k,font:hei,weight:"bold")#v]} else {[]}
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:36pt,top:45.35pt,bottom:36pt),columns:2)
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
  let field(title,value,english:false,step:31.2pt)=if has(value) {
    let fs=10.5pt
    block(width:100%,above:0pt,below:0pt,{
      set text(font:if english {latin} else {serif},size:fs,top-edge:fs,bottom-edge:0pt,lang:if english {"en"} else {"zh"})
      set par(first-line-indent:0pt,leading:step - fs,spacing:step - fs,justify:true)
      if english {strong(title)} else {text(title,font:hei,weight:"bold")}
      value
    })
  }
  let zn=m("keywords_list",default:())
  let en=m("keywords_en_list",default:())
  let front=block(width:100%,{
    v(13.65pt)
    center-row(m("title"),16pt,hei,bold:true,after:17pt,step:21pt)
    if not blind {
      center-row(authors(false),10.5pt,serif,above:7pt,after:18.5pt)
      center-row(affils(false),10.5pt,serif,step:19pt,after:30pt)
    }
    field([摘要：],s("abstract"))
    if zn.len()>0 {field([关键词：],zn.join("；"),step:31.2pt)}
    let classes=(tagged([中图分类号：],m("clc")),tagged([文献标识码：],m("document_code"))).filter(has)
    if classes.len()>0 {field([],classes.join([　　　　]))}
    let ecc=m("eeacc")
    field([EEACC：],str(ecc))
    center-row(m("title_en"),16pt,latin,bold:true,above:12pt,after:8pt,step:20pt)
    if not blind {
      center-row(authors(true),10.5pt,latin,above:5pt,after:5pt,step:16pt)
      center-row(affils(true),10.5pt,latin,step:16pt,after:23pt)
    }
    field([Abstract: ],s("abstract-en"),english:true,step:30pt)
    if en.len()>0 {field([Key words: ],en.join("; "),english:true,step:30pt)}
  })
  set heading(numbering:"1.1")
  show heading:it=>context {
    let counter-value=counter(heading).at(it.location())
    let printed=if it.numbering==none {[]} else {numbering(it.numbering,..counter-value)}
    let size=if it.level==1 {12pt} else {10.5pt}
    block(width:100%,sticky:true,above:7.8pt,below:7.8pt,{
      set par(first-line-indent:0pt,justify:false)
      text(font:hei,size:size,weight:"bold",top-edge:size,bottom-edge:0pt,[#printed#if has(printed) {h(.7em)}#it.body])
    })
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
      text(font:serif,size:10.5pt,[#it.supplement#if has(num) {h(.35em);num}#h(.65em)#it.body])
    }))
  }
  set figure(gap:5pt)
  show figure.where(kind:image):set block(above:pitch,below:pitch)
  set table(stroke:none,inset:(x:3.5pt,y:2.7pt),align:center+horizon)
  show table:it=>context {
    let head=it.children.first(default:none)
    if head==none or head.func()!=table.header or it.children.any(c=>c.func() in (table.hline,table.vline)) {it}
    else {
      let loc=here().position()
      let next-mark=context {
        if here().page() > loc.page {
          let owner=query(figure.where(kind:table)).filter(f=>{
            let at=f.location().position()
            at.page < loc.page or (at.page==loc.page and at.y <= loc.y)
          }).last(default:none)
          if owner!=none {
            let seq=counter(figure.where(kind:table)).at(owner.location()).first()
            align(center,text(font:serif,size:10.5pt,[表 #(seq)（续）]))
          }
        }
      }
      let colspan=it.columns.len()
      let args=it.fields()
      let cells=args.remove("children")
      table(..args,table.header(table.cell(colspan:colspan,inset:0pt,stroke:none,block(height:13pt,width:100%,next-mark)),
        table.hline(stroke:.75pt),..head.children,table.hline(stroke:.45pt),repeat:true),
        ..cells.slice(1),table.hline(stroke:.75pt))
    }
  }
  show table:set text(font:latin+serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  let biography(a,detail,phone,email,address,role)=if a!=none and (has(detail) or has(phone) or has(email) or has(address)) {
    [#text(role,font:hei,weight:"bold")#a.name#if has(detail) {[#detail]}]
    let parts=(tagged([电话：],phone),tagged([邮箱：],email),tagged([地址：],address)).filter(has)
    if parts.len()>0 {linebreak();parts.join(linebreak())}
  } else {[]}
  let article()={
    s("body")
    if not blind and has(s("acknowledgements")) {
      block(above:15.6pt,[#text(font:hei,weight:"bold",[致谢：])#s("acknowledgements")])
    }
    let bib=slots.at("bib_entries",default:())
    if bib.len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
      block(sticky:true,above:15.6pt,below:9pt,align(center,text(font:hei,size:12pt,weight:"bold",[参考文献])))
      set text(font:serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:22pt,leading:20.7pt,spacing:20.7pt,justify:true)
      {slots.at("bib_manual", default: none)}
      for e in bib {
        [#e.label#h(.55em)#if e.target!=none {label(e.target)}#e.body]
        parbreak()
      }
    }
    if not blind {
      let a=people.first(default:none)
      let corr=people.find(p=>has(m("corresponding")) and p.name==m("corresponding"))
      let notes=(tagged([基金项目：],m("funding")),biography(a,m("first_bio"),m("first_phone"),
        if a==none {""} else {a.at("email",default:"")},m("first_address"),[作者简介：]),
        biography(corr,m("corresponding_bio"),m("corresponding_phone"),
          if corr==none {""} else {corr.at("email",default:"")},m("corresponding_address"),[通讯作者：])).filter(has)
      if notes.len()>0 {
        block(above:15.6pt,{
          set par(first-line-indent:0pt,leading:13.5pt,spacing:13.5pt,justify:false)
          notes.join(parbreak())
        })
      }
    }
    if not blind and has(s("author-photos")) {s("author-photos")}
    let render-appendix(doc) = {
      counter(heading).update(0)
      set heading(supplement: [附录], numbering: (..args) => {
        let ns = args.pos()
        if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
        else { numbering("A.1", ..ns) }
      })
      let nodes = doc.fields().at("children", default: (doc,))
      let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
      let part(content, letter) = {
        for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
        counter(math.equation).update(0)
        let num(n) = letter + str(n)
        show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
        set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
        content
      }
      if cuts.len() == 0 {
        heading(numbering: none)[附录 A]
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
    if has(s("appendix")) { render-appendix(s("appendix")) }
  }
  context {
    if measure(front,width:184.6mm).height < 23cm {
      place(top,scope:"parent",float:true,clearance:14pt,front)
      article()
    } else {
      set page(columns:1)
      front
      set page(columns:2)
      article()
    }
  }
}
