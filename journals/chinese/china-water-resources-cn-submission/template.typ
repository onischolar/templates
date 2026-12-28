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
      show math.equation.where(block:true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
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
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let pv(k)=if blind{""}else{g(k)}
  let aa=if blind{()}else{meta.authors}
  let zh=(..latin-serif,..zh-serif)
  let fangsong=zh-fangsong
  let ens=latin-serif
  let unit-rows=pv("author_units").split("\n")
  let rows=aa.enumerate().map(((i,a))=>{
    let v=unit-rows.at(i,default:"")
    if v!=""{v.split("｜").filter(s=>s!="")}else{a.affiliation_list.map(u=>u.name).filter(x=>x!="").dedup()}
  })
  let units=rows.flatten().dedup()
  let orgs=aa.map(a=>a.affiliation_list).flatten()
  let english-unit(u)={let a=orgs.find(x=>x.name==u and x.at("name_en",default:"")!="");if a==none{""}else{a.name_en}}
  let en-auth=pv("authors_en").split("\n")
  let en-units=pv("units_en").split("\n")
  let people(en:false)=aa.enumerate().map(((i,a))=>{
    let n=if en{en-auth.at(i,default:"")}else{a.name}
    let ids=rows.at(i).map(r=>str(units.position(x=>x==r)+1)).join(",")
    if n!=""{[ #n#if ids!="" and units.len()>1{super(ids)} ]}else{[]}
  }).filter(x=>x!=[]).join(if en{[, ]}else{[，]})
  let affiliations(en:false)={
    let data=units.enumerate().map(((i,u))=>{
      let supplied=en-units.at(i,default:"")
      let v=if en{if supplied!=""{supplied}else{english-unit(u)}}else{u}
      if v==""{[]}else if units.len()>1{[#(i + 1). #v]}else{[#v]}
    }).filter(x=>x!=[])
    if data.len()>0{[(#data.join(if en{[; ]}else{[；]}))]}else{[]}
  }
  let has(k)=k in slots and slots.at(k)!=[]
  let row(c,size:12pt,step:18pt,font:zh,w:"regular",centred:false,justify:false,after:12pt)=block(width:100%,below:after,{
    set text(font:font,size:size,weight:w,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:step - size,spacing:step - size,justify:justify)
    if centred{align(center,c)}else{c}
  })
  let field(n,value,size:12pt,step:18pt,font:zh,head:zh-sans)=if value not in ("",[],none){
    row([#text(n,font:head,weight:"bold")#value],size:size,step:step,font:font)
  }
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),header:none,footer:none,numbering:none)
  set text(font:fangsong,size:15pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:13pt,spacing:25pt,justify:true)
  if meta.title!=""{v(8pt);row(meta.title,size:18pt,step:24pt,font:zh-sans,centred:true)}
  if aa.len()>0{
    row(people(),size:14pt,step:28pt,font:zh-kai,centred:true)
    if units.len()>0{row(affiliations(),size:14pt,step:28pt,font:zh-kai,centred:true,after:24pt)}
  }
  if has("abstract"){field([摘　要：],slots.abstract,size:12pt,step:28pt)}
  if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"),size:12pt,step:28pt)}
  if g("title_en")!=""{row(g("title_en"),size:16pt,step:21pt,font:ens,w:"bold",centred:true)}
  if pv("authors_en")!=""{row(people(en:true),size:14pt,step:18pt,font:ens,centred:true)}
  if pv("units_en")!="" or units.any(u=>english-unit(u)!=""){row(affiliations(en:true),size:12pt,step:16pt,font:ens,centred:true)}
  if has("abstract-en"){field([Abstract: ],slots.at("abstract-en"),size:12pt,step:16pt,font:ens,head:ens)}
  if meta.keywords_en_list.len()>0{field([Keywords: ],meta.keywords_en_list.join("; "),size:12pt,step:16pt,font:ens,head:ens)}
  let tags=(("classification",[中图分类号：]),("document_code",[文献标识码：]),("manuscript_no",[文章编号：])).filter(((k,t))=>g(k)!="" and (not blind or k!="manuscript_no"))
  if tags.len()>0{row(tags.map(((k,t))=>[#t#g(k)]).join(h(.8em)),size:12pt,step:28pt,font:zh-sans)}
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1{numbering("一、",a.first())}
    else if a.len()==2{numbering("1.",a.last())}
    else if a.len()==3{[（#a.last()）]}
    else{numbering("①",a.last())}
  })
  show heading: set text(font:zh-sans,size:15pt,weight:"bold")
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:2):set text(font:fangsong)
  show heading.where(level:3):set text(font:fangsong)
  show heading: set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:false)
  show heading: set block(above:13pt,below:13pt,sticky:true)
  show heading.where(level:1):set block(above:17pt,below:16.5pt,sticky:true)
  show heading.where(level:1):it=>pad(left:2em,it)
  show heading.where(level:2):it=>pad(left:2em,it)
  show heading.where(level:3):it=>pad(left:2em,it)
  show figure.caption:set text(size:15pt,font:zh-kai)
  show figure.caption:set par(first-line-indent:0pt,leading:13pt,spacing:13pt,justify:false)
  show figure.caption:set align(center)
  set figure.caption(separator:h(.45em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:.5pt)
  show table:set text(font:fangsong,size:12pt)
  show table:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show math.equation.where(block:true):set math.equation(numbering:"(1)",number-align:right)
  slots.body
  if has("appendix"){render-appendix(slots.appendix)}
  if not blind and has("acknowledgements"){field([致谢：],slots.acknowledgements,size:15pt,step:28pt,font:fangsong)}
  if slots.bibliography not in (none,[]){
    heading([参考文献：],numbering:none)
    render-bib(slots.bibliography,size:15pt,leading:13pt,entry-spacing:13pt)
  }
  if not blind{
    if has("biography"){field([作者简介：],slots.biography,size:12pt,step:28pt,font:fangsong)}
    else{field([作者简介：],g("first_author"),size:12pt,step:28pt,font:fangsong)}
    field([通信作者：],g("correspondence"),size:12pt,step:28pt,font:fangsong)
    field([基金项目：],g("funding"),size:12pt,step:28pt,font:fangsong)
    field([必备信息：],g("contact"),size:12pt,step:28pt,font:fangsong)
  }
  let ai=(
    未使用:[本论文在写作、数据处理、图表生成及思想形成过程中未使用生成式人工智能工具。],
    仅语言辅助:[本论文仅在语言层面使用生成式人工智能工具，未用其生成或修改研究内容、数据、方法或结论。作者对全文的准确性、原创性及科学性负责。],
    辅助部分非核心文本:[本论文使用生成式人工智能工具辅助部分非核心文本，相关内容均经人工核实与实质性修改。人工智能工具未参与数据解读、结果讨论及结论形成等核心科学判断。],
  ).at(g("ai_use"),default:none)
  if ai!=none{field([生成式人工智能工具使用情况声明：],ai,size:14pt,step:28pt,font:fangsong)}
}
