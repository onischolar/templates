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
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let affs=authors.map(a=>a.affiliation_list).flatten()
  let units=affs.map(u=>u.name).filter(has).dedup()
  let unit-en(u)={
    let a=affs.find(x=>x.name==u and has(x.at("name_en",default:none)))
    if a!=none{a.name_en}
  }
  let aname(a,en:false)={
    let name=if en{a.at("name_en",default:"")}else{a.name}
    let numbers=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup()
      .map(u=>str(units.position(x=>x==u)+1))
    [#name#if units.len()>1 and numbers.len()>0{super(numbers.join(","))}]
  }
  let unitline(en:false)=units.enumerate()
    .filter(((i,u))=>not en or has(unit-en(u))).map(((i,u))=>[
      #if units.len()>1{[#(i+1). ]}#if en{unit-en(u)}else{u}
    ]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,
    numbering:"1",number-align:center+bottom,footer-descent:25%)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  let pitch=if g("line_spacing")=="double"{27.6pt}else{20.7pt}
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:pitch - 12pt,spacing:pitch - 12pt)
  let row(c,fs:10.5pt,pitch:17pt,font:zh-serif,weight:"regular",style:"normal",where:left)=block(width:100%,{
    set text(font:font,size:fs,weight:weight,style:style,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:where==left)
    align(where,c)
  })
  if named and (authors.len()>0 or has(g("funding")) or has(g("correspondence")) or has(g("conflict")) or has(g("contact")) or has(g("author_bio"))){
    row(meta.title,fs:19.5pt,pitch:29pt,font:zh-strong,weight:"bold",where:center)
    if authors.len()>0{row(authors.map(a=>aname(a)).join("　"),font:zh-kai,fs:12pt,where:center)}
    if units.len()>0{row(unitline(),where:center)}
    if has(g("title_en")){row(g("title_en"),font:latin-serif,fs:14pt,pitch:21pt,weight:"bold",where:center)}
    let ea=authors.filter(a=>has(a.at("name_en",default:none)))
    if ea.len()>0{row(ea.map(a=>aname(a,en:true)).join(", "),font:latin-serif,where:center)}
    if units.any(u=>has(unit-en(u))){row(unitline(en:true),font:latin-serif,where:center)}
    for (k,tag) in (("author_bio","第一作者："),("correspondence","通信作者："),
      ("contact","联系方式："),("conflict","利益冲突声明：")){
      if has(g(k)){row([#strong(tag)#g(k)])}
    }
    if not has(g("contact")){
      for a in authors.filter(a=>has(a.at("email",default:none))){
        row([#a.name：#a.email])
      }
    }
    if has(g("funding")){
      place(bottom,float:true,block(width:100%,row([#strong[基金项目：]#g("funding")],fs:9pt,pitch:14pt)))
    }
    pagebreak()
  }
  row(meta.title,fs:19.5pt,pitch:29pt,font:zh-strong,weight:"bold",where:center)
  v(6pt)
  let abst(en:false)={
    let keys=("objective","methods","results","conclusion")
    let label=if en{("Objective","Methods","Results","Conclusion")}else{("目的","方法","结果","结论")}
    let src=keys.zip(label).map(((k,l))=>{
      let c=s("abstract-"+(if en{"en"}else{"zh"})+"-"+k)
      if has(c){[#strong(l) #c]}
    }).filter(v=>v!=none)
    if src.len()>0{src.join([　])}
    else{s(if en{"abstract-en"}else{"abstract"})}
  }
  if has(abst()){row([#text(font:zh-strong)[\[摘要\]] #abst()],font:zh-serif,fs:10.5pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[\[关键词\]]#meta.keywords_list.join("；")],font:zh-serif,fs:10.5pt)}
  if has(g("classification")){row([#strong[\[中图分类号\]] #g("classification")],fs:9pt)}
  if has(g("title_en")){
    v(8pt)
    row(g("title_en"),font:latin-serif,fs:14pt,pitch:21pt,weight:"bold",where:left)
  }
  if has(abst(en:true)){row([#strong[Abstract:] #abst(en:true)],font:latin-serif,fs:11pt,pitch:17pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  v(9pt)
  set heading(numbering:(..nums)=>[#numbering("1.1.1",..nums.pos())#h(1em)],supplement:none)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  set footnote.entry(clearance:12pt,gap:3pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):t=>if t.body.func()==align{t}else{
        context align(center,text(font:latin-serif)[Fig #numbering(c.numbering,..c.counter.get()) #t.body])
        parbreak()
      }
      align(center,c)
    }
    f
  }
  show figure.where(kind:table):f=>{
    let parts=f.body.at("children",default:())
    let bilingual=f.caption!=none and parts.len()==2 and parts.first().func()==table
    show block.where(above:.35em):it=>if not bilingual or it.body.func()==align{it}
    show figure.caption.where(position:top):c=>block(width:100%,sticky:true,align(center,{
      c
      if bilingual{
        show block.where(above:.35em):it=>if it.body.func()!=align{
          context align(center,text(font:latin-serif)[Tab #numbering(c.numbering,..c.counter.get()) #it.body])
        }
        parts.last()
      }
    }))
    f
  }
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  s("body")
  if has(s("appendix")){render-appendix(s("appendix"))}
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) or slots.bib_entries.len()>0{
    block(sticky:true,row([\[参考文献\]],fs:12pt,font:zh-strong,weight:"bold",where:center))
    let lines(k)={
      let a=(:)
      for ln in g(k).split("\n"){
        let parts=ln.split("=")
        if parts.len()>1 and parts.first()!=""{a.insert(parts.first(),parts.slice(1).join("="))}
      }
      a
    }
    let tr=lines("translated_refs")
    let ov=lines("reference_override")
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    if slots.bib_entries.len()>0 and (tr.len()>0 or ov.len()>0){
      render-bib(slots.at("bib_manual",default:none),size:9pt,leading:if g("line_spacing")=="double"{11.7pt}else{6.5pt})
      let entries=slots.bib_entries.map(e=>{
        let c=ov.at(e.key,default:e.body)
        let trans=tr.at(e.key,default:none)
        e.insert("body",if has(trans){[#c#linebreak()#text(font:latin-serif,trans)]}else{c})
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:9pt,leading:if g("line_spacing")=="double"{11.7pt}else{6.5pt})
    }else{render-bib(slots.bibliography,size:9pt,leading:if g("line_spacing")=="double"{11.7pt}else{6.5pt})}

  }
}
