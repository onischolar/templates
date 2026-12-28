#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-caption-en-above
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let rec=au.map(a=>a.affiliation_list).flatten()
  let units=rec.map(u=>u.name).filter(has).dedup()
  let en-unit(n)={
    let u=rec.find(a=>a.name==n and has(a.at("name_en",default:none)))
    if u!=none{u.name_en}
  }
  let author(a,en:false)={
    let n=if en{a.name_en}else{a.name}
    let ns=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup()
      .map(u=>str(units.position(x=>x==u)+1))
    let star=if a.at("corresponding",default:false){"*"}else{""}
    let mark=(if units.len()>1{ns.join("，")}else{""})+star
    [#n#if has(mark){super(mark)}]
  }
  let row(c,font:zh-serif,size:9.71pt,pitch:16.69pt,weight:"regular",
    where:left,indent:0pt,inset:0pt,above:0pt,below:auto,sticky:false,style:"normal")={
    block(width:100%,above:above,below:if below==auto{pitch - size}else{below},sticky:sticky,{
      set text(font:font,size:size,weight:weight,style:style,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:indent,leading:pitch - size,spacing:pitch - size,justify:where==left)
      pad(x:inset,align(where,c))
    })
  }
  let first=if g("first_page").match(regex("^[0-9]+$"))!=none{int(g("first_page"))}else{1}
  let issue=[#if has(g("volume")){[第#g("volume")卷]} #if has(g("issue")){[第#g("issue")期]}]
  let issue-en=[#if has(g("volume")){[Vol. #g("volume")]}#if has(g("issue")){[，No. #g("issue")]}]
  let date=[#if has(g("year")){[#g("year")年]} #if has(g("month")){[#g("month")月]}]
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(width:216mm,height:291mm,margin:(left:54.3pt,right:51pt,top:76pt,bottom:54pt),
    header-ascent:8pt,
    header:context{
      let ix=counter(page).get().first()
      let n=first+ix - 1
      set text(font:zh-serif,size:8.32pt,top-edge:8.32pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:2.7pt,spacing:2.7pt)
      if ix==1{
        grid(columns:(1fr,1.5fr,1fr),align:(left,center,right),
          issue,[草　业　学　报],g("page_range"),
          text(font:latin-serif,issue-en),text(font:latin-serif,[ACTA PRATACULTURAE SINICA]),date)
      }else if calc.even(n){
        grid(columns:(1fr,3fr,1fr),align:(left,center,right),str(n),text(font:latin-serif,[ACTA PRATACULTURAE SINICA]),text(font:latin-serif,issue-en))
      }else{
        grid(columns:(1fr,2fr,1fr),align:(left,center,right),issue,[草业学报 #date],str(n))
      }
      line(length:100%,stroke:.5pt)
    })
  set text(font:zh-serif,size:9.71pt,lang:"zh",top-edge:9.71pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.98pt,spacing:6.98pt,justify:true)
  let notes=(
    if has(g("received")) or has(g("revised")){[
      #if has(g("received")){[收稿日期：#g("received")]}
      #if has(g("received")) and has(g("revised")){[；]}
      #if has(g("revised")){[改回日期：#g("revised")]}
    ]}else{[]},
    if named and has(g("funding")){[基金项目：#g("funding")]}else{[]},
    if named and has(g("author_bio")){[作者简介：#g("author_bio")]}else{[]},
    if named and has(g("correspondence")){[\*通信作者 Corresponding author. #g("correspondence")]}else{[]}
  ).filter(has)
  if notes.len()>0{
    place(bottom,float:true,clearance:10pt,{
      for n in notes{row(n,size:7.4pt,pitch:11.5pt,inset:16pt)}
    })
  }
  if has(g("doi")){row([DOI：#g("doi")],font:latin-serif,size:7.4pt,pitch:12pt,sticky:true)}
  if named and has(g("citation_zh")){row(g("citation_zh"),size:7.4pt,pitch:13pt)}
  if named and has(g("citation_en")){row(g("citation_en"),font:latin-serif,size:7.4pt,pitch:13pt)}
  row(meta.title,font:zh-strong,size:19.42pt,weight:"bold",pitch:23pt,above:14pt,below:21pt,sticky:true)
  if au.len()>0{
    row(au.map(a=>author(a)).join("，"),font:zh-serif,size:12.95pt,pitch:18pt,sticky:true)
  }
  if units.len()>0{
    row([( #units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#u]).join("；") )],
      size:7.4pt,pitch:12pt,below:14pt,sticky:true)
  }
  if has(s("abstract")){
    row([#text(font:zh-strong,weight:"bold")[摘要：]#s("abstract")],size:8.32pt,pitch:14.5pt,inset:31.4pt)
  }
  if meta.keywords_list.len()>0{
    row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:8.32pt,pitch:14.5pt,inset:31.4pt,below:25pt,sticky:true)
  }
  if has(g("title_en")){
    row(g("title_en"),font:latin-serif,weight:"bold",size:12.95pt,pitch:20.6pt,below:5pt,sticky:true)
  }
  let eng=au.filter(a=>has(a.at("name_en",default:none)))
  if eng.len()>0{row(eng.map(a=>author(a,en:true)).join("，"),font:latin-serif,size:9.71pt,pitch:14pt,sticky:true)}
  let us=units.enumerate().filter(((i,u))=>has(en-unit(u)))
  if us.len()>0{row(us.map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#en-unit(u)]).join("；"),
    font:latin-serif,size:8.32pt,pitch:16pt,style:"italic",below:12pt)}
  if has(s("abstract-en")){row([#strong[Abstract：]#s("abstract-en")],font:latin-serif,size:9.71pt,pitch:16.69pt)}
  if meta.keywords_en_list.len()>0{
    row([#strong[Key words：]#meta.keywords_en_list.join("；")],font:latin-serif,size:9.71pt,pitch:16.69pt,below:15pt)
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:9.71pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6.98pt,spacing:6.98pt,justify:false)
  show heading:set block(sticky:true,above:6.98pt,below:6.98pt)
  show heading.where(level:1):h=>context{
    let next=query(selector(heading).after(h.location())).first(default:none)
    if h.body in ([引言],[前言],[Introduction]) and (next==none or next.level==1){
      counter(heading).update(0)
    }else{h}
  }
  set footnote.entry(separator:line(length:40%,stroke:.4pt),clearance:12pt,gap:4pt)
  show footnote.entry:set text(font:zh-serif,size:7.4pt,top-edge:7.4pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6.98pt,below:6.98pt)
  set figure(gap:3pt)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:zh-strong,size:8.32pt,weight:"regular",top-edge:8.32pt,bottom-edge:0pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3.2pt,spacing:3.2pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(left,c))
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):b=>if b.body.func()==align{b}else{
        context align(left,text(font:latin-serif,weight:"bold")[Fig. #numbering(c.numbering,..c.counter.get()) #b.body])
        parbreak()
      }
      align(left,c)
    }
    f
  }
  show figure.where(kind:table):f=>{
    show block.where(above:.35em,sticky:true):b=>{
      let n=numbering(f.numbering,..f.caption.counter.at(f.location()))
      block(width:100%,sticky:true,above:3pt,align(left,{
        set text(font:latin-serif,weight:"bold")
        grid(columns:(auto,1fr),column-gutter:.5em,align:(left,left),[Table #n],b.body)
      }))
    }
    f
  }
  set table(align:left+top,inset:(x:3pt,y:2.5pt))
  show table.cell:set text(size:7.4pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)",number-align:end)
  s("body")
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
  if has(s("appendix")){render-appendix(s("appendix"), bare:{heading(numbering:none)[附录]})}
  if named and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  if has(s("bibliography")){
    row([#text(font:zh-strong)[参考文献] #text(font:latin-serif,weight:"bold")[References：]],
      size:9.71pt,pitch:15pt,sticky:true,above:6pt,below:4pt)
    if has(g("reference_entries")) and slots.bib_entries.len()>0{
      let fixes=g("reference_entries").split("\n").map(l=>l.split("｜")).filter(p=>p.len()==2 and has(p.last()))
      let entries=slots.bib_entries.map(e=>{
        let f=fixes.find(p=>p.first()==e.key)
        if f!=none{e.body=text(f.last())}
        e
      })
      let manual=s("bib_manual")
      if has(manual){render-bib(manual,size:8.32pt,leading:6.15pt)}
      render-bib(oni-bib-default(entries:entries),size:8.32pt,leading:6.15pt)
    }else{render-bib(s("bibliography"),size:8.32pt,leading:6.15pt)}
  }
}
