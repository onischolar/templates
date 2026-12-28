#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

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
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]), layout: p => {
    let captions = { p.words; p.captions }
    if p.above {
      captions
      if p.kind == table { v(3pt) }
      p.body
    } else {
      p.body
      captions
    }
    if p.note != none {
      block(above: 0.35em, align(left, text(size: 0.85em, p.note)))
    }
    p.footnotes
  })
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let people=if signed{meta.authors}else{()}
  let raw=people.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=raw.dedup(key:u=>u.name)
  let eng(u)=raw.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let ids(a,en:false)=a.affiliation_list.filter(u=>has(u.name) and (not en or eng(u)!=none)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let names(en:false)=people.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    if has(n){[#n#if ids(a,en:en).len()>0{super(ids(a,en:en).join(","))}]}
  }).filter(has).join(if en{[, ]}else{[，]})
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(left:31.75mm,right:29.75mm,y:25.4mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:3.6pt,spacing:3.6pt,justify:true)
  let center-row(c,size:10.5pt,font:zh-serif,weight:"regular",pitch:15.6pt,above:2pt,below:2pt,sticky:true)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:false)
      align(center,c)
    })
  }
  let para(c,size:10.5pt,font:zh-serif,above:3.6pt,below:3.6pt)=if has(c){
    block(width:100%,above:above,below:below,{
      set text(font:font,size:size,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:15.6pt - size,spacing:15.6pt - size,justify:true)
      align(left,c)
    })
  }
  let abstract(en:false)={
    let k=if en{"_en"}else{""}
    let labels=if en{("Objective","Literature Scope","Methods","Results","Limitations","Conclusions")}else{("目的","文献范围","方法","结果","局限","结论")}
    let keys=("purpose","scope","method","result","limitation","conclusion")
    let pieces=()
    let supplied=slot(if en{"abstract-en"}else{"abstract"})
    if has(supplied){pieces.push(supplied)}
    if not has(supplied){
      for (i,key) in keys.enumerate(){
        let val=get("abstract_"+key+k)
        if has(val){pieces.push([#strong[#text("["+labels.at(i)+"]")]#val])}
      }
    }
    if pieces.len()>0{
      para([#strong[#if en{[Abstract: ]}else{[摘要：]}]#pieces.join([ ])],font:if en{latin-serif}else{zh-serif})
    }
  }
  center-row(meta.title,size:22pt,weight:"bold",pitch:31.2pt,above:0pt,below:4pt)
  center-row(names())
  for (i,u) in units.enumerate(){center-row([#super(str(i+1)) (#u.name)])}
  abstract()
  if meta.keywords_list.len()>0{para([#strong[关键词：]#meta.keywords_list.join("；")],above:0pt,below:0pt)}
  if has(get("classification")){para([#strong[分类号：]#get("classification")],above:0pt)}
  center-row(get("title_en"),font:latin-serif,size:22pt,weight:"bold",pitch:31.2pt,above:13pt,below:4pt)
  center-row(names(en:true),font:latin-serif)
  for (i,u) in units.enumerate(){
    let a=eng(u)
    if a!=none{center-row([#super(str(i+1)) (#a.name_en)],font:latin-serif)}
  }
  abstract(en:true)
  if meta.keywords_en_list.len()>0{para([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,above:0pt,below:10pt)}
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt)
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if n.len()<=2{numbering("1.1",..n)}
    else if n.len()==3{numbering("（1）",n.last())}
    else if n.len()==4{numbering("①",n.last())}
    else{numbering("1)",n.last())}
  })
  show heading.where(level:1):set text(font:zh-serif,size:15pt,weight:"bold",top-edge:15pt)
  show heading.where(level:2):set text(font:zh-serif,size:14pt,weight:"bold",top-edge:14pt)
  show heading.where(level:3):set text(font:zh-serif,size:14pt,weight:"regular",top-edge:14pt)
  show heading.where(level:4):set text(font:zh-serif,size:12pt,weight:"bold",top-edge:12pt)
  show heading:set par(first-line-indent:0pt,leading:3.6pt,justify:false)
  show heading:set block(above:4pt,below:4pt,sticky:true)
  set figure(numbering:"1",gap:3pt)
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"regular",top-edge:10.5pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:4pt,below:4pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  slot("body")
  if signed and has(slot("acknowledgements")){para([致谢：#slot("acknowledgements")])}
  if has(slot("appendix")){render-appendix(slot("appendix"))}
  if has(slot("bibliography")) or has(slot("bib_manual")){
    block(width:100%,sticky:true,above:5pt,below:3.6pt,strong[参考文献：])
    render-bib(slot("bibliography"),size:9pt,leading:4.2pt,hanging-indent:1.5em)
  }
  if signed{
    if has(get("corresponding")){para([#strong[通讯作者 (Corresponding author)：]#get("corresponding")],size:9pt)}
    if has(get("funding")){para([#strong[基金项目：]#get("funding")])}
    if has(get("funding_en")){para(get("funding_en"),font:latin-serif)}
    if has(get("contribution")){para([#strong[作者贡献声明：]#linebreak()#get("contribution")])}
    if has(get("conflict")){para([#strong[利益冲突声明：]#linebreak()#get("conflict")])}
    if has(get("data_availability")){para([#strong[数据可用性声明：]#linebreak()#get("data_availability")])}
    if has(get("ai_use")){para([#strong[AI使用声明：]#linebreak()#get("ai_use")])}
  }
}
