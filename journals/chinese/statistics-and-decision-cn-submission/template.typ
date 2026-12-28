#import "/__oni__/prelude.typ": *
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
 let named=not meta.is_blind
 let a=if named{meta.authors}else{()}
 let listed=a.map(x=>x.affiliation_list.map(y=>y.name)).flatten().filter(x=>x!=none and x!="").dedup()
 let present(v)=v!=none and v!="" and v!=[]
 let f(k)=meta.at(k,default:none)
 let slot(k)=slots.at(k,default:[])
 let extra=if named and present(f("unit_groups")){f("unit_groups").split("\n").map(row=>row.split("|")).filter(row=>row.len()==2 and row.first() in listed and row.last()!="")}else{()}
 let group(x)={
  let row=extra.find(y=>y.first()==x)
  if row!=none{row.last()}else{x}
 }
 let groups=listed.map(group).dedup()
 let members(g)=listed.filter(x=>group(x)==g)
 let code(x)={
  let g=group(x)
  let n=str(groups.position(y=>y==g)+1)
  let m=members(g)
  if m.len()>1{n+numbering("a",m.position(y=>y==x)+1)}else{n}
 }
 let short(x,g)=if x.starts-with(g) and x!=g{x.slice(g.len())}else{x}
 let authors(note:none)=if a.len()>0{
  align(center,block(width:100%,above:6pt,below:6pt,a.map(x=>{
   let nums=x.affiliation_list.map(y=>y.name).dedup().filter(y=>y in listed).map(code)
   [#x.name#if nums.len()>0{super(nums.join(","))}]
  }).join("，")+if note!=none{footnote(numbering:n=>[ #h(0pt)],note)}))
  if groups.len()>0{
   align(center,block(width:100%,above:5pt,below:7pt,[(#groups.enumerate().map(((i,g))=>{
    let m=members(g)
    if m.len()==1{[#(i+1). #m.first()]}
    else{[#(i+1). #g #m.enumerate().map(((j,x))=>[#numbering("a",j+1)#short(x,g)]).join("；")]}
   }).join("；"))]))
  }
 }
 let field(label,v)=if present(v){par([#strong(label)#v])}
 let H(x)=block(width:100%,sticky:true,above:9pt,below:5pt,x)
 set page(paper:"a4",margin:25.4mm,header:counter(footnote).update(0),footer-descent:4.5mm,numbering:"1",number-align:center)
 set document(title:meta.title,author:a.map(x=>x.name))
 set text(font:(latin-serif,zh-serif).flatten(),size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(leading:6pt,spacing:6pt,justify:true,first-line-indent:(amount:2em,all:true))
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:25%,stroke:.45pt),clearance:6pt,gap:4.5pt,indent:0pt)
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(leading:6pt,spacing:6pt,first-line-indent:0pt)
 let blocks=slots.body.fields().at("children",default:())
 let first=blocks.find(x=>x.func()==heading)
 let intro=first!=none and (first.body==[引言] or first.body==[引 言] or first.body==[绪论])
 set heading(numbering:(..p)=>{
  let a=p.pos()
  if a.len()==1 and intro{str(a.first()-1)}
  else if a.len()>=4{numbering("（1）",a.last())}
  else{
   let nums=if intro{(a.first()-1,)+a.slice(1)}else{a}
   nums.map(str).join(".")
  }
 })
 show heading:it=>context {
  let title=if it.numbering==none{it.body}else{[#counter(heading).display(it.numbering) #it.body]}
  block(width:100%,sticky:true,above:7pt,below:5pt,text(font:zh-serif,size:12pt,weight:"regular",title))
 }
 set math.equation(numbering:"(1)")
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(.7em)])
 show figure.caption:set align(center)
 show figure.caption:set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
 show figure.caption:set text(font:zh-sans,size:9pt,weight:"bold",top-edge:9pt,bottom-edge:0pt)
 set figure(gap:8pt)
 show figure: set block(above:16.6pt,below:16.6pt)
 set table(stroke:none,inset:(x:4pt,y:3pt))
 show table:set text(size:9pt)
 show table:t=>{
  let h=t.children.at(0,default:none)
  if h!=none and h.func()==table.header and not t.children.any(e=>e.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 let title(v,en:false)=align(center,block(width:100%,sticky:true,below:7pt,text(font:if en{latin-serif}else{zh-serif},size:12pt,v)))
 title(meta.title)
 if present(f("subtitle")){title(f("subtitle"))}
 if named and a.len()>0{
  let note=if present(f("funding")) or present(f("bio")) or present(f("contact")) or present(slot("acknowledgements")){
   [
    #field("基金项目：",f("funding"))
    #field("作者简介：",f("bio"))
    #field("联系方式：",f("contact"))
    #field("致谢：",slot("acknowledgements"))
   ]
  }
  authors(note:note)
  if note!=none{counter(footnote).update(0)}
 }
 field("摘 要：",slot("abstract"))
 if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"))}
 field("中图分类号：",f("clc"))
 field("文献标识码：",f("doc_code"))
 field("文章编号：",f("article_code"))
 slots.body
 if slots.at("bibliography",default:none) not in (none,[]){
  H[参考文献：]
  slots.bibliography
 }
 if present(slot("appendix")){render-appendix(slot("appendix"))}
 {
  set text(font:latin-serif,lang:"en")
  if present(f("title_en")){v(8pt);title(f("title_en"),en:true)}
  field("Abstract: ",slot("abstract-en"))
  if meta.keywords_en_list.len()>0{field("Keywords: ",meta.keywords_en_list.join("; "))}
 }
}
