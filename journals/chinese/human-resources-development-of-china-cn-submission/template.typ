#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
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
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let records=authors.map(a=>a.affiliation_list).flatten().filter(u=>u.name not in (none,""))
  let units=records.map(u=>u.name).dedup()
  let names(en:false)=authors.filter(a=>not en or a.at("name_en",default:"") not in (none,"")).map(a=>{
    let name=if en{a.name_en}else{a.name}
    let listed=a.affiliation_list.filter(u=>u.name in units and (
      not en or records.any(r=>r.name==u.name and r.at("name_en",default:"") not in (none,""))
    ))
    let ix=listed.map(u=>str(units.position(n=>n==u.name)+1)).dedup()
    [#name#if units.len()>1 and ix.len()>0{super(ix.join(","))}]
  })
  let unit-line(en:false)=units.enumerate().map(((i,u))=>{
    let ue=records.find(x=>x.name==u and x.at("name_en",default:"") not in (none,""))
    let name=if en{if ue==none{""}else{ue.name_en}}else{u}
    if name!=""{[#if units.len()>1{[#(i+1). ]}#name]}
  }).filter(x=>x!=none)
  let size=10.5pt
  let pitch=16.5pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:19mm,top:22mm,bottom:20mm),
    columns:2,numbering:"1",footer:context align(center,text(size:9pt,str(counter(page).get().first()))))
  set columns(gutter:19pt)
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set heading(numbering:"1.1")
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location())) ]}
    block(width:100%,sticky:true,above:pitch,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      align(left,text(font:zh-sans,size:if h.level==1{14pt}else{size},[#n#h.body]))
    })
  }
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:30%,stroke:.4pt),gap:4pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let full(c,font:zh-serif,size:size,weight:"regular",where:center,gap:lead)=block(
    width:100%,above:gap,below:gap,align(where,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(3pt,pitch - size),spacing:lead,justify:where==left)
      c
    })
  )
  let front={
    full(meta.title,font:zh-sans,size:20pt,gap:12pt)
    if authors.len()>0{
      full(names().join("　"),font:zh-serif,size:12pt,gap:7pt)
      let u=unit-line()
      if u.len()>0{full([（#u.join("；")）],size:10pt,gap:3pt)}
    }
    pad(left:12pt,right:12pt,{
      set text(font:zh-kai,size:10pt,top-edge:10pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt)
      if has("abstract"){[#text(font:zh-sans)[摘　要]　#s("abstract")];parbreak()}
      if meta.keywords_list.len()>0{[#text(font:zh-sans)[关键词]　#meta.keywords_list.join("；")];parbreak()}
      if g("classification")!=""{[#text(font:zh-sans)[中图分类号]　#g("classification")]}

    })
  }
  if g("revision_note")!=""{
    set page(columns:1)
    full([修改说明：#g("revision_note")],where:left)
  }
  place(top,scope:"parent",float:true,clearance:pitch,front)
  if not meta.is_blind{
    let notes=(
      if g("received_date")!=""{[收稿日期：#g("received_date")]},
      if g("funding")!=""{[基金项目：#g("funding")]},
      if g("corresponding_author")!=""{[通讯作者：#g("corresponding_author")]},
    ).filter(x=>x!=none)
    if g("corresponding_author")==""{
      let mail=authors.filter(a=>a.at("email",default:"") not in (none,"")).map(a=>[#a.name　邮箱：#a.email])
      if mail.len()>0{notes.push(mail.join("；"))}
    }
    if notes.len()>0{footnote(numbering:n=>[],notes.join(linebreak()));counter(footnote).update(0)}
  }
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.8em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:lead,below:lead)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
  if not meta.is_blind and has("acknowledgements"){full([致谢：#s("acknowledgements")],where:left)}
  if has("bibliography"){
    block(width:100%,above:pitch,below:lead,sticky:true,align(left,text(font:zh-sans,size:10pt)[参考文献]))
    set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    render-bib(s("bib_manual"),size:9pt,leading:5pt,hanging-indent:1.4em)
    let entries=slots.bib_entries.sorted(key:e=>if e.lang=="zh"{0}else{1})
    let numbered=entries.enumerate().map(((i,e))=>{
      e.insert("label",[#(i+1).])
      e
    })
    oni-bib-default(entries:numbered,mode:"hanging",hanging-indent:1.4em,leading:5pt)
  }
  if has("appendix"){render-appendix(s("appendix"))}
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    set page(columns:1)
    if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
      if g("title_en")!=""{full(g("title_en"),font:latin-serif,size:14pt,weight:"bold",gap:10pt)}
      if authors.len()>0{
        let en=names(en:true)
        if en.len()>0{full(en.join("　"),font:latin-serif,size:10pt)}
        let u=unit-line(en:true)
        if u.len()>0{full([(#u.join("; "))],font:latin-serif,size:9pt,gap:3pt)}
      }
      if has("abstract-en"){full([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:10pt,where:left)}
      if meta.keywords_en_list.len()>0{
        full([#strong[Key Words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:10pt,where:left)
      }
    }
  }
}
