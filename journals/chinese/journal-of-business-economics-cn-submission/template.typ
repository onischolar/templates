#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)={let x=meta.at(k,default:"");if x==none{""}else{x}}
  let sl(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,[],"",[ ])
  let pitch=15.6pt
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let translated(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let num(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=authors.enumerate().map(((i,a))=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let idx=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(num)
    if ok(name){[#name#if units.len()>1 and idx.len()>0{super(idx.join(","))}]}
  }).filter(ok).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let items=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#num(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if items.len()>0{[(#items.join(if en{[; ]}else{[；]}))]}
  }
  let row(c,fs:12pt,p:23.4pt,font:zh-serif,weight:"regular",style:"normal",at:left,above:0pt,below:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,style:style,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:p - fs,spacing:p - fs,justify:at==left)
      align(at,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:31.8mm,y:25.4mm),header:none,numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:pitch - 10.5pt,spacing:pitch - 10.5pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  let notes()={
    if not blind{
      if (g("funding"),g("author_bio")).any(ok){line(length:26%,stroke:.5pt)}
      if ok(g("funding")){row([#super("①") #strong[基金项目：]#g("funding")],fs:9pt,p:15.6pt)}
      if ok(g("author_bio")){row([#if not ok(g("funding")){super("①")}#strong[作者简介：]#g("author_bio")],fs:9pt,p:15.6pt)}
    }
  }
  row([专投],fs:10.5pt,p:15.6pt)
  row([#meta.title#if not blind and (g("funding"),g("author_bio")).any(ok){super("①")}],fs:18pt,p:23.4pt,font:zh-strong,weight:"bold",at:center,above:12pt,below:12pt)
  row(names(),fs:10.5pt,p:15.6pt,at:center)
  row(addresses(),fs:10.5pt,p:15.6pt,at:center,below:10pt)
  if ok(notes()){place(bottom,float:true,clearance:10pt,notes())}
  if ok(sl("abstract")){row([#strong[摘 要：]#sl("abstract")],fs:10.5pt,p:pitch)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],fs:10.5pt,p:pitch)}
  row(g("title_en"),fs:14pt,p:23.4pt,font:latin-serif,weight:"bold",at:center,above:16pt,below:12pt)
  row(names(en:true),fs:10.5pt,p:15.6pt,font:latin-serif,at:center)
  row(addresses(en:true),fs:10.5pt,p:15.6pt,font:latin-serif,style:"italic",at:center,below:12pt)
  if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:10.5pt,p:pitch,font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:10.5pt,p:pitch,font:latin-serif)}
  v(pitch - 10.5pt)
  let body=sl("body")
  set heading(numbering:(..p)=>{
    let n=p.pos()
    if n.len()==1{numbering("一、",n.first())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else if n.len()==4{numbering("（1）",n.last())}
    else{numbering("1）",n.last())}
  })
  show heading:set text(font:zh-strong,size:14pt,weight:"regular")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10.5pt)
  show heading:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  show heading:set block(sticky:true,above:10pt,below:5.1pt)
  set math.equation(numbering:"(1)",number-align:right)
  let foot=counter(footnote)
  let circ(n)=if n<=20{numbering("①",n)}else{str(n)}
  let mark(n,p)=context{
    let first=query(footnote).find(x=>x.location().page()==p)
    let idx=if first==none{n}else{calc.max(1,n - foot.at(first.location()).first()+1)}
    circ(idx+if p==1 and not blind and (g("funding"),g("author_bio")).any(ok){1}else{0})
  }
  set footnote(numbering:n=>context mark(n,here().page()))
  show footnote.entry:e=>context{
    let loc=e.note.location()
    set text(font:zh-serif,size:9pt)
    set par(first-line-indent:(amount:18pt,all:true),leading:6.6pt,spacing:6.6pt)
    block(width:100%,[#link(loc,mark(foot.at(loc).first(),loc.page()))#h(.7em)#e.note.body])
  }
  show figure.where(kind:image):set figure(supplement:[图],gap:4pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:8pt,below:8pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  set table(stroke:none,align:center+top,inset:(x:3pt,y:3pt))
  show table.cell:set text(font:zh-kai,size:9pt)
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
    block(sticky:true,row([参考文献：],fs:10.5pt,p:pitch,font:zh-strong,above:6pt))
    render-bib(sl("bibliography"),size:9pt,leading:6.6pt,hanging-indent:18pt)
  }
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
  if ok(sl("appendix")){ render-appendix(sl("appendix")) }
}
