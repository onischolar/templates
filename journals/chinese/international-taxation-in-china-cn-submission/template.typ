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
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)={let x=meta.at(k,default:"");if x==none{""}else{x}}
  let sl(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,[],"",[ ])
  let pitch=17.25pt
  let chosen(a)=a.affiliation_list.slice(0,calc.min(a.affiliation_list.len(),1))
  let all=authors.map(chosen).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let translated(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let num(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=authors.enumerate().map(((i,a))=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let idx=chosen(a).map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(num)
    if ok(name){[#name#if units.len()>1 and idx.len()>0{super(idx.join(","))}]}
  }).filter(ok).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let items=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#num(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if items.len()>0{[#sym.bracket.l#items.join(if en{[; ]}else{[；]})#sym.bracket.r]}
  }
  let row(c,fs:12pt,p:23.4pt,font:zh-serif,weight:"regular",at:left,above:0pt,below:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:p - fs,spacing:p - fs,justify:at==left)
      align(at,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,header:none,numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:pitch - 12pt,spacing:pitch - 12pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  let notes()={
    if not blind{
      if (g("funding"),g("contact")).any(ok){line(length:26%,stroke:.5pt)}
      if ok(g("funding")){row([#super("*") 基金项目：#g("funding")],fs:9pt,p:13.5pt)}
      if ok(g("contact")){row([通讯信息：#g("contact")],fs:9pt,p:13.5pt)}
    }
  }
  row([#meta.title#if not blind and ok(g("funding")){super("*")}],fs:15pt,p:20pt,at:center,below:9pt)
  row(if ok(g("subtitle")){[——#g("subtitle")]},fs:15pt,p:20pt,at:center,below:9pt)
  row(names(),fs:12pt,p:pitch,at:center)
  row(addresses(),fs:12pt,p:pitch,at:center,below:9pt)
  if ok(notes()){place(bottom,float:true,clearance:10pt,notes())}
  if ok(sl("abstract")){row([#strong[内容提要：]#sl("abstract")],p:pitch)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],p:pitch)}
  row(g("title_en"),fs:15pt,p:20pt,font:latin-serif,at:center,above:12pt,below:9pt)
  row(names(en:true),fs:12pt,p:pitch,font:latin-serif,at:center)
  row(addresses(en:true),fs:12pt,p:pitch,font:latin-serif,at:center,below:9pt)
  if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],p:pitch,font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],p:pitch,font:latin-serif)}
  v(pitch - 12pt)
  let body=sl("body")
  set heading(numbering:(..p)=>{
    let n=p.pos()
    if n.len()==1{numbering("一、",n.first())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else if n.len()==4{numbering("（1）",n.last())}
    else{numbering("1）",n.last())}
  })
  show heading:set text(font:zh-serif,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:pitch - 12pt,spacing:pitch - 12pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:pitch - 12pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图],gap:4pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:8pt,below:8pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  set table(stroke:none,align:center+top,inset:(x:3pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not h.children.any(x=>x.func()==table.hline or x.func()==table.vline) and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
      table(columns:t.columns,align:t.at("align",default:center+top),inset:t.at("inset",default:(x:3pt,y:3pt)),stroke:none,
        table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  show figure.where(kind:table):f=>{
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if t.func()!=table or f.caption==none{f}else{
      block(width:100%,sticky:true,above:8pt,below:f.gap,f.caption)
      set align(center)
      show block:set block(breakable:true)
      t
      bits.slice(1).join()
      v(8pt)
    }
  }
  body
  if not blind and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")],p:pitch)}
  if ok(sl("bibliography")){
    block(sticky:true,row([参考文献],p:pitch,weight:"bold",above:6pt))
    render-bib(sl("bibliography"),size:12pt,leading:5.25pt)
  }
  if ok(sl("appendix")){render-appendix(sl("appendix"))}
}
