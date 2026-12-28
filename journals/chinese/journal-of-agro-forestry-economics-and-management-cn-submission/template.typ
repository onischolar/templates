#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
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
  let val(k)=meta.at(k,default:none)
  let part(k)=slots.at(k,default:none)
  let has(x)=x not in ("",none,[],())
  let named=not val("is_blind")
  let people=if named{meta.at("authors",default:())}else{()}
  let pool=people.map(p=>p.affiliation_list).flatten().filter(u=>has(u.name))
  let keys=pool.map(u=>u.name).dedup()
  let index(k)=str(keys.position(x=>x==k)+1)
  let translated(k)=pool.filter(u=>u.name==k).map(u=>u.at("name_en",default:none)).find(has)
  let point=10.5pt
  let small=9pt
  let pitch=13pt
  let gap=pitch - point
  let run(x,size,font:zh-serif,weight:"regular")=text(font:font,size:size,top-edge:size,bottom-edge:0pt,weight:weight,x)
  let center-line(x,size,font:zh-serif,weight:"regular",after:10pt)=if has(x){
    block(width:100%,sticky:true,below:after,align(center,{
      set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
      run(x,size,font:font,weight:weight)
    }))
  }
  let field(k,x,font:zh-serif,label-font:zh-sans,after:gap)=if has(x){
    block(below:after,{
      set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:true)
      [#run(k,small,font:label-font,weight:"bold")#run(x,small,font:font)]
    })
  }
  let profiles(en:false)={
    let key=if en{"name_en"}else{"name"}
    let visible=if en{keys.filter(k=>has(translated(k)))}else{keys}
    let marked=people.enumerate().filter(((_,p))=>has(p.at(key,default:none))).map(((i,p))=>{
      let ids=p.affiliation_list.map(u=>u.name).filter(k=>k in visible).dedup()
      let author=if not en and p.name.match(regex("^\\p{Han}{2}$"))!=none{
        p.name.clusters().join("  ")
      }else{p.at(key)}
      [#author#if keys.len()>1 and ids.len()>0{super(ids.map(index).join(","))}#if val("corresponding_index")==i+1{super([\*])}]
    })
    if marked.len()>0{
      center-line(marked.join(if en{", "}else{"，"}),if en{point}else{14pt},font:if en{latin-serif}else{zh-serif})
      let units=visible.map(k=>[#if keys.len()>1{index(k)+". "}#if en{translated(k)}else{k}])
      if units.len()>0{
        center-line([(#units.join(if en{"; "}else{"；"}))],small,font:if en{latin-serif}else{zh-serif})
      }
    }
  }
  let border=place(top+left,dx:24pt,dy:24pt,
    rect(width:210mm-48pt,height:297mm-48pt,inset:0pt,stroke:.5pt,fill:none))
  set document(title:meta.title,author:people.map(p=>p.name))
  set page(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer:none,background:border)
  set text(font:zh-serif,lang:"zh",size:point,top-edge:point,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:gap,spacing:gap,justify:true)
  set heading(numbering:(..ns)=>{
    let p=ns.pos()
    let n=p.last()
    if p.len()==1{[#numbering("一",n)、]}
    else if p.len()==2{[（#numbering("一",n)）]}
    else if p.len()==3{[#n、]}
    else if p.len()==4{[（#n）]}
    else{numbering("1.1",..p.slice(3))}
  })
  show heading:it=>context{
    let n=if it.numbering==none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))}
    block(width:100%,sticky:true,above:gap,below:gap,{
      set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
      run([#h(2em)#n#if n!=[]{h(.35em)}#it.body],if it.level==1{14pt}else{point},weight:"bold")
    })
  }

  set figure(numbering:"1",gap:4pt)
  show figure:set text(size:small/.85)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context{
    if measure(it,width:210mm-180pt).height < 145mm{block(breakable:false,it)}else{it}
  }
  show figure.where(kind:image):it=>context{
    if it.placement==none{set block(above:pitch, below:pitch);it}
    else{set place(clearance:calc.max(pitch.to-absolute(),place.clearance.to-absolute()));it}
  }
  show figure.caption:it=>context{
    let n=it.counter.display(it.numbering)
    block(width:100%,sticky:it.kind==table,align(center,{
      set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
      run([#it.supplement #n#h(.65em)#it.body],point,weight:"bold")
    }))
  }
  set table(stroke:none,inset:(x:3pt,y:3pt),align:center)
  show table:t=>{
    let top=t.children.first(default:none)
    if top!=none and top.func()==table.header and not t.children.any(x=>x.func() in (table.vline,table.hline)){
      let opts=t.fields()
      let cs=opts.remove("children")
      table(..opts,table.header(table.hline(stroke:.5pt),..top.children,
        table.hline(stroke:.5pt),repeat:top.at("repeat",default:true)),..cs.slice(1),table.hline(stroke:.5pt))
    }else{t}
  }
  show table:set text(font:zh-serif,size:small,top-edge:small,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
  show table:it=>block(width:100%,breakable:true,align(center,it))
  set math.equation(numbering:"(1)")
  set footnote.entry(separator:line(length:33%,stroke:.45pt),clearance:6pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(size:small,top-edge:small,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block

  center-line(meta.title,22pt,weight:"bold",after:12pt)
  profiles()
  field([摘要：],part("abstract"),after:8pt)
  field([关键词：],meta.at("keywords_list",default:()).join("；"),after:12pt)
  if has(val("title_en")) or has(part("abstract-en")) or has(meta.at("keywords_en",default:none)){
    center-line(val("title_en"),12pt,font:latin-serif,weight:"bold")
    profiles(en:true)
    field([Abstract: ],part("abstract-en"),font:latin-serif,label-font:latin-serif)
    field([Keywords: ],meta.at("keywords_en_list",default:()).join("; "),font:latin-serif,label-font:latin-serif,after:8pt)
  }
  part("body")
  if has(part("appendix")){render-appendix(part("appendix"))}
  if named and has(part("acknowledgements")){block(above:gap,below:gap,part("acknowledgements"))}
  if has(part("bibliography")){
    block(sticky:true,above:gap,below:5pt,run([参考文献],small,font:zh-sans,weight:"bold"))
    set text(font:zh-serif,size:small,top-edge:small,bottom-edge:0pt)
    render-bib(part("bibliography"),size:small,leading:gap,entry-spacing:gap)
  }
  if named{field([作者简介：],val("author_bio"))}
}
