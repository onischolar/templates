#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let has(k)=slots.at(k,default:[])!=[]
  let get(k)=meta.at(k,default:"")
  let split(v)=if v=="" or v==none{()}else{v.split(regex("\\s*[；;]\\s*")).filter(x=>x!="")}
  let au(a,k)=a.affiliation_list.filter(u=>u.name!="").map(u=>if k=="affiliation_en"{u.at("name_en",default:"")}else{u.name})
  let serif=(..latin-serif,..zh-serif)
  let sans=(..latin-sans,..zh-sans)
  let kai=(..latin-serif,..zh-kai)
  let plain(x)=if x.has("text"){x.text}else if x.has("children"){x.children.map(plain).join()}else if x.has("body"){plain(x.body)}else{""}

  let cor=authors.filter(a=>a.at("corresponding",default:false))
  let receipt=if named{get("received_date")}else{""}
  let funding=if named{get("funding")}else{""}
  let bio=if named{get("first_author_note")}else{""}
  let first-meta=if not named{[]}else{
    if receipt!=""{[收稿日期：#receipt];linebreak()}
    if funding!=""{[基金项目：#funding];linebreak()}
    if bio!=""{[作者简介：#bio];linebreak()}
    if cor.len()>0 or get("corresponding_note")!=""{
      let cs=cor.map(a=>{
        let mail=a.at("email",default:"");let position=a.at("position",default:a.at("academic_title",default:""))
        [#a.name#if position!=""{[，#position]}#if mail!=""{[，E-mail：#link("mailto:"+mail,mail)]}]
      }).join("；")
      [通信作者：#if get("corresponding_note")!=""{get("corresponding_note")}else{cs}]
    }
  }
  let first-foot=context {
    if here().page()==1 and first-meta!=[]{
      set text(font:serif,size:8.5pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
      block(width:100%,{line(length:39mm,stroke:.5pt);first-meta})
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:25.4mm,right:25.4mm,top:25.4mm,bottom:if first-meta!=[]{33mm}else{25.4mm}),columns:2,header:none,footer:first-foot,numbering:none)
  set columns(gutter:6mm)
  set text(font:serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),justify:true,leading:5pt,spacing:5pt)
  show regex("[!-~]{48,}"):it=>it.text.clusters().chunks(10).map(x=>x.join()).join(sym.zws)
  let printed(body,font:serif,size:12pt,weight:"regular",place:left,above:0pt,below:0pt,keep:false)=block(width:100%,sticky:keep,above:above,below:below,align(place,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    body
  }))

  let intro(it)=it.depth==1 and (plain(it.body) in ("引言","前言","绪论"))
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len() < 4{a.map(str).join(".")}
    else if a.len()==4{numbering("1)",a.last())}else{numbering("a)",a.last())}
  })
  show heading:it=>context{
    if not intro(it){
      let raw=plain(it.body)
      let current=counter(heading).at(it.location())
      let prior=query(selector(heading.where(level:1)).before(it.location()))
      let shift=if prior.len()>0 and intro(prior.first()){1}else{0}
      let n=(calc.max(1,current.first() - shift),)+current.slice(1)
      let prefix=if it.numbering==none or raw.match(regex("^[0-9]+(?:[.．][0-9]+)*[.．]?[ \\u3000]+"))!=none{[]}else{[#numbering(it.numbering,..n)#h(.65em)]}
      printed(prefix+it.body,font:if it.depth <= 2{sans}else{serif},size:if it.depth==1{12pt}else{10.5pt},weight:if it.depth <= 2{"bold"}else{"regular"},above:5pt,below:5pt,keep:true)
    }
  }
  set footnote(numbering:"1")
  show footnote.entry:set text(size:8.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  set figure.caption(separator:h(.65em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:serif,size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set table(inset:(x:2.5pt,y:2.4pt),stroke:none)
  show table:set text(size:8pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:t=>{
    let header=t.children.first(default:none)
    if header!=none and header.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      block(breakable:true,table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.85pt),..header.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.85pt)))
    }else{t}
  }
  let units=authors.map(a=>au(a,"affiliation")).flatten().dedup()
  let affiliation-numbers(a)=if units.len() < 2{""}else{au(a,"affiliation").dedup().map(u=>str(units.position(x=>x==u)+1)).join(",")}
  let people(english:false)={
    let key=if english{"name_en"}else{"name"}
    let label-name(a)=if english {
      let words=a.at(key,default:"").split(" ")
      ((upper(words.first(default:"")),)+words.slice(1)).join(" ")
    } else {a.name}
    let displayed=authors.filter(a=>label-name(a)!="")
    if displayed.len()>0{
      printed(displayed.map(a=>[#label-name(a)#if affiliation-numbers(a)!=""{super(affiliation-numbers(a))}]).join(if english{", "}else{"，"}),font:if english{latin-serif}else{kai},place:center,below:4pt)
      printed({
      for (i,u) in units.enumerate(){
        let v=if not english{u}else{displayed.map(a=>{
          let j=au(a,"affiliation").position(x=>x==u)
          if j==none{""}else{au(a,"affiliation_en").at(j,default:"")}
        }).find(x=>x!="")}
        if v!=none{ [#if units.len()>1{[#(i+1). #h(.25em)]}#v]; if i < units.len() - 1 { [；] } }
      }
      },font:if english{latin-serif}else{serif},size:10.5pt,place:center)

    }
  }

  let front={
    printed(meta.title,font:sans,size:16pt,weight:"bold",place:center,below:5pt,keep:true)
    if get("subtitle")!=""{printed([——#get("subtitle")],size:13pt,place:center,below:4pt)}
    people()
    if has("abstract"){printed([*摘要：*#slots.abstract],size:10.5pt,above:4pt)}
    if meta.keywords_list.len()>0{printed([*关键词：*#meta.keywords_list.join("；")],size:10.5pt)}
    if get("clc")!=""{printed([中图分类号：#get("clc")],size:10.5pt)}
  }
  place(top,scope:"parent",float:true,clearance:8pt,block(width:100%,front))
  slots.body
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
  if has("appendix"){
    render-appendix(slots.appendix,heading-style:v=>printed(v,font:sans,weight:"bold",above:5pt,keep:true))
  }
  if named and has("acknowledgements"){printed([*致谢：*#slots.acknowledgements],size:9pt,above:5pt)}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
    printed([参考文献],font:sans,size:10.5pt,weight:"bold",above:5pt,below:3pt,keep:true)
    let translated=get("reference_translations").split("\n").map(x=>x.split("|")).filter(x=>x.len()>1)
    let refs=slots.bib_entries.map(e=>{
      let match=if e.lang=="zh"{translated.find(x=>x.first()==e.key or x.first()==str(e.index))}else{none}
      if match==none{e}else{
        let value=match.slice(1).join("|")
        if value==""{e}else{e+(body:[#e.body#linebreak()#value#if not value.ends-with("(in Chinese)"){[ (in Chinese)]}],)}
      }
    })
    render-bib(({render-bib(slots.at("bib_manual", default: none));if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:refs)}}),size:8.5pt,leading:4pt,entry-spacing:4pt)
  }
  if get("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0 or has("aigc-statement") or get("aigc_statement")!="" {
    set page(columns:1)
    if get("title_en")!=""{printed(get("title_en"),font:latin-serif,size:14pt,weight:"bold",place:center,above:4pt,keep:true)}
    if get("subtitle_en")!=""{printed([—#get("subtitle_en")],font:latin-serif,size:12pt,place:center)}
    people(english:true)
    if has("abstract-en"){printed([*Abstract:* #slots.at("abstract-en")],font:latin-serif,size:10pt,above:4pt)}
    if meta.keywords_en_list.len()>0{printed([*Keywords:* #meta.keywords_en_list.join("; ")],font:latin-serif,size:10pt)}
    if has("aigc-statement"){printed([*AIGC使用情况声明：*#slots.at("aigc-statement")],size:9pt,above:5pt)}
    else if get("aigc_statement")!=""{printed([*AIGC使用情况声明：*#get("aigc_statement")],size:9pt,above:5pt)}
  }
}
