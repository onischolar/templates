#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)={let x=meta.at(k,default:"");if x==none{""}else{x}}
  let sl(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,[],"",[ ])
  let cn=latin-serif+zh-serif
  let hei=zh-strong
  let row(c,size:10.5pt,pitch:15.6pt,font:cn,weight:"regular",at:left,above:0pt,below:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:at==left)
      align(at,c)
    })
  }
  let units=authors.map(a=>a.affiliation_list).flatten()
  let translated(u)=units.find(x=>x.name==u.name and ok(x.at("name_en",default:"")))
  let author-groups(en:false)={
    let groups=()
    for a in authors{
      let key=a.affiliation_list.map(u=>u.name).filter(ok).dedup()
      let last=groups.at(-1,default:none)
      if last!=none and last.units==key{
        let q=groups.pop()
        q.people.push(a)
        groups.push(q)
      }else{groups.push((units:key,people:(a,),aff:a.affiliation_list))}
    }
    for group in groups{
      let names=group.people.map(a=>a.at(if en{"name_en"}else{"name"},default:"")).filter(ok)
      if names.len()>0{
        row(names.join(h(1.4em)),size:12pt,pitch:17pt,at:center,above:4pt)
        let aff=group.aff.map(u=>if en{let tr=translated(u);if tr!=none{tr.name_en}}else{u.name}).filter(ok).dedup()
        for u in aff{row([( #u )],size:9pt,pitch:14pt,at:center)}
        let emails=group.people.map(a=>a.at("email",default:"")).filter(ok).dedup()
        if emails.len()>0{row([(E-mail: #emails.join("; "))],size:9pt,pitch:14pt,at:center)}
      }
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:561.21pt,height:806.7pt,margin:(left:72pt,right:92.8pt,top:74pt,bottom:82pt),numbering:"1",number-align:bottom+center,header:context{
    if counter(page).get().first()>1 and ok(g("short_title")){
      set text(font:cn,size:9pt)
      align(center,g("short_title"))
      line(length:100%,stroke:.45pt)
    }
  })
  set text(font:cn,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  set footnote.entry(separator:line(length:42%,stroke:.45pt),clearance:9pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:cn,size:8.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.1pt,spacing:4.1pt)
  row([#meta.title#if not blind and ok(g("funding")){footnote(numbering:_=>[],[基金项目：#g("funding")])}],size:19pt,pitch:29.5pt,font:hei,weight:"bold",at:center,above:18pt,below:12pt)
  if not blind and ok(g("funding")){counter(footnote).update(0)}
  author-groups()
  if not blind and ok(g("corresponding_email")){row([(E-mail: #g("corresponding_email"))],size:9pt,pitch:14pt,at:center)}
  if ok(sl("abstract")){row([#text(font:hei,weight:"bold")[摘 要]#h(1em)#sl("abstract")],size:9.5pt,pitch:14.5pt,above:15pt)}
  if meta.keywords_list.len()>0{row([#text(font:hei,weight:"bold")[关键词]#h(1em)#meta.keywords_list.join("；")],size:9.5pt,pitch:14.5pt)}
  if ok(g("msc")){row([#strong[MR(2020) 主题分类号]#h(.75em)#g("msc")],size:9.5pt,pitch:14.5pt)}
  if ok(g("clc")){row([#strong[中图分类号]#h(1em)#g("clc")],size:9.5pt,pitch:14.5pt)}
  set heading(numbering:"1.1")
  show heading:set text(font:hei,weight:"bold",size:12pt)
  show heading.where(level:2):set text(size:10.5pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10.5pt)
  show heading:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  show heading:set block(sticky:true,above:12pt,below:5.1pt)
  show figure.where(kind:"theorem").or(figure.where(kind:"lemma"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"proposition"),figure.where(kind:"remark"),figure.where(kind:"example")):f=>{
    show strong:set text(font:hei)
    f
  }
  show figure.where(kind:"proof"):f=>{
    set text(style:"italic")
    f
  }
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:cn,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show figure.caption:set align(center)
  set table(stroke:none,align:left+top,inset:(x:4pt,y:2.5pt))
  show table.cell:set text(font:cn,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show figure.where(kind:table):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    let t=parts.first()
    if t.func()!=table or f.caption==none{f}else{
      let n=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let token=("amas-table",f.location())
      let headers=t.children.at(0,default:none)
      block(width:100%,sticky:true,above:10pt,below:f.gap,{
        metadata(token)
        f.caption
      })
      set align(center)
      show block:set block(breakable:true)
      if headers!=none and headers.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
        let cont=table.cell(colspan:t.columns.len(),stroke:none,inset:0pt,align:center,context{
          let anchor=query(metadata).find(x=>x.value==token)
          if anchor!=none and here().page()>anchor.location().page(){
            block(width:100%,above:0pt,below:0pt,{text(font:cn,size:9pt)[表#n（续）];v(4pt)})
          }
        })
        table(columns:t.columns,align:t.at("align",default:left+top),inset:t.at("inset",default:(x:4pt,y:2.5pt)),stroke:none,
          table.header(cont,table.hline(stroke:.75pt),..headers.children,table.hline(stroke:.45pt)),
          ..t.children.slice(1),table.hline(stroke:.75pt))
      }else{t}
      parts.slice(1).join()
      v(10pt)
    }
  }
  sl("body")
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if ok(sl("appendix")){render-appendix(sl("appendix"), bare:{heading(numbering:none)[附录]})}
  if not blind and ok(sl("acknowledgements")){row([#strong[致谢]#h(1em)#sl("acknowledgements")],above:8pt)}
  if slots.bib_entries.len()>0 or ok(sl("bibliography")){
    row([参考文献],size:12pt,font:hei,weight:"bold",at:center,above:12pt,below:5pt)
    let manual=(slots.at("bib_manual", default: none))
    if ok(manual){render-bib(manual,size:9pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:20pt)}
    let overrides=g("reference_text").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and x.last()!="")
    let style(value)={
      let items=value.split("*")
      if calc.rem(items.len(),2)==0{text(value)}else{items.enumerate().map(((i,x))=>text(x,style:if calc.rem(i,2)==0{"normal"}else{"italic"})).join()}
    }
    for e in slots.bib_entries{
      let override=overrides.find(x=>x.first()==e.key)
      let b=if override!=none{style(override.last())}else{e.body}
      set text(font:cn,size:9pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
      [#block(width:100%,breakable:false,above:0pt,below:4.5pt,
      if e.label==none{set par(hanging-indent:20pt);b}else{grid(columns:(20pt,1fr),align:left+top,e.label,b)})#if e.target!=none{label(e.target)}]
    }
  }
  if ok(g("title_en")) or ok(sl("abstract-en")){
    row(g("title_en"),size:14pt,pitch:19pt,weight:"bold",at:center,above:15pt,below:8pt)
    author-groups(en:true)
    if not blind and ok(g("corresponding_email")){row([(E-mail: #g("corresponding_email"))],size:9pt,pitch:14pt,at:center)}
    if ok(sl("abstract-en")){row([#strong[Abstract]#h(1em)#sl("abstract-en")],size:9.5pt,pitch:14.5pt,above:12pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words]#h(1em)#meta.keywords_en_list.join("; ")],size:9.5pt,pitch:14.5pt)}
    if ok(g("msc")){row([#strong[MR(2020) Subject Classification]#h(.75em)#g("msc")],size:9.5pt,pitch:14.5pt)}
    if ok(g("clc")){row([#strong[Chinese Library Classification]#h(1em)#g("clc")],size:9.5pt,pitch:14.5pt)}
  }
}
