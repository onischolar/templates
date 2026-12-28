#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let rec=au.map(a=>a.affiliation_list).flatten()
  let units=rec.map(u=>u.name).filter(has).dedup()
  let tr(u)=rec.find(x=>x.name==u and has(x.at("name_en",default:none)))
  let index(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=au.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let nums=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or tr(u)!=none)).dedup().map(index)
    if has(n){[#n#if units.len()>1 and nums.len()>0{super(nums.join(","))}]}
  }).filter(has).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let rows=units.filter(u=>not en or tr(u)!=none).map(u=>[#if units.len()>1{[#index(u). ]}#if en{tr(u).name_en}else{u}])
    if rows.len()>0{[(#rows.join(if en{[; ]}else{[；]}))]}
  }
  let row(c,font:zh-serif,size:10.5pt,pitch:19.3pt,weight:"regular",where:left,
    indent:0pt,above:0pt,below:0pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      let ld=calc.max(2pt,pitch - size)
      set par(first-line-indent:indent,leading:ld,spacing:ld,justify:where==left)
      align(where,c)
    })
  }
  let first=if g("first_page").match(regex("^[0-9]+$"))!=none{int(g("first_page"))}else{1}
  let issue=[#if has(g("volume")){[第#g("volume")卷]} #if has(g("issue")){[第#g("issue")期]}]
  let issue-en=[#if has(g("volume")){[Vol. #g("volume")]}#if has(g("issue")){[, No. #g("issue")]}]
  let date=[#if has(g("year")){[#g("year")年]} #if has(g("month")){[#g("month")月]}]
  let date-en=[#if has(g("month_en")){g("month_en")} #g("year")]
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(x:56.15pt,top:78pt,bottom:56.7pt),
    columns:2,header-ascent:5pt,header:context{
      let n=counter(page).get().first()
      set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:7.55pt,spacing:7.55pt)
      if n==1{
        grid(columns:(1fr,2fr,1fr),align:(left,center,right),issue,[计　　　量　　　学　　　报],text(font:latin-serif,issue-en),
          date,text(font:latin-serif)[ACTA METROLOGICA SINICA],text(font:latin-serif,date-en))
      }else if calc.even(n){
        let short=if has(g("short_title")){g("short_title")}else{meta.title}
        grid(columns:(1fr,3fr,1fr),align:(left,center,right),issue,
          [#if au.len()>0{au.first().name}#if au.len()>1{[ 等：]}#short],str(first+n - 1))
      }else{
        grid(columns:(1fr,2fr,1fr),align:(left,center,right),str(first+n - 1),[计　量　学　报],date)
      }
      line(length:100%,stroke:.5pt)
    })
  set columns(gutter:28.35pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:8.8pt,spacing:8.8pt,justify:true)
  let front=block(width:100%,{
    row(meta.title,size:22pt,pitch:30pt,where:center,above:18pt,below:30pt,sticky:true)
    row(names(),font:zh-kai,size:14pt,pitch:18.4pt,where:center,below:7pt,sticky:true)
    row(addresses(),size:9pt,pitch:16.55pt,where:center,below:15.6pt,sticky:true)
    block(width:100%,inset:(x:19pt),{
      if has(s("abstract")){row([#strong[摘要：]#s("abstract")],size:9pt,pitch:16.55pt,indent:18pt)}
      if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],size:9pt,pitch:16.55pt,indent:18pt)}
      let info=(("classification","中图分类号："),("document_code","文献标识码："),("article_number","文章编号：")).filter(p=>has(g(p.first())))
      if info.len()>0{row(info.map(((k,n))=>[#strong(n)#g(k)]).join(h(1em)),size:9pt,pitch:16.55pt,indent:18pt)}
      row(g("title_en"),font:latin-sans,size:14pt,pitch:20pt,weight:"bold",where:center,above:18pt,below:14pt,sticky:true)
      row(names(en:true),font:latin-serif,size:10.5pt,pitch:18pt,where:center,below:8pt,sticky:true)
      row(addresses(en:true),font:latin-serif,size:9pt,pitch:16.55pt,where:center,below:15.6pt,sticky:true)
      if has(s("abstract-en")){row([#strong[Abstract：]#s("abstract-en")],font:latin-serif,size:9pt,pitch:16.55pt,indent:18pt)}
      if meta.keywords_en_list.len()>0{row([#strong[Key words：]#meta.keywords_en_list.join("；")],font:latin-serif,size:9pt,pitch:16.55pt,indent:18pt)}
    })
  })
  place(top,scope:"parent",float:true,clearance:15.6pt,front)
  let notes=(
    if has(g("received")) or has(g("revised")){[
      #if has(g("received")){[收稿日期：#g("received")]}
      #if has(g("received")) and has(g("revised")){[；]}
      #if has(g("revised")){[修回日期：#g("revised")]}
    ]}else{[]},
    if named and has(g("funding")){[基金项目：#g("funding")]}else{[]}
  ).filter(has)
  if notes.len()>0{
    place(bottom,scope:"parent",float:true,clearance:10pt,{
      line(length:33%,stroke:.5pt)
      for n in notes{row(n,size:7.5pt,pitch:13.75pt)}
    })
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-kai,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-fangsong,size:14pt,weight:"regular")
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:8.8pt,spacing:8.8pt,justify:false)
  show heading:set block(sticky:true,above:8.8pt,below:8.8pt)
  show heading.where(level:1):set block(above:20pt,below:19.3pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:8.8pt,below:8.8pt)
  set figure(gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show figure.caption:set par(first-line-indent:0pt,leading:7.55pt,spacing:7.55pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):b=>if b.body.func()==align{b}else{
        context align(center,text(font:latin-serif)[Fig. #numbering(c.numbering,..c.counter.get()) #b.body])
        parbreak()
      }
      align(center,c)
    }
    f
  }
  show figure.where(kind:table):f=>{
    show block.where(above:.35em,sticky:true):b=>{
      let n=numbering(f.numbering,..f.caption.counter.at(f.location()))
      block(width:100%,sticky:true,above:3pt,align(center,{
        set text(font:latin-serif)
        let caption=b.body.fields().at("child",default:b.body)
        [Tab. #n #caption]
      }))
    }
    f
  }
  set table(align:center+top,inset:(x:3pt,y:2.5pt))
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:7.55pt,spacing:7.55pt)
  set math.equation(numbering:"(1)",number-align:end)
  set footnote.entry(clearance:12pt,gap:4pt,separator:line(length:33%,stroke:.5pt))
  show footnote.entry:set text(size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6.25pt,spacing:6.25pt)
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
  if named and has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
  if has(s("bibliography")){
    row([［参 考 文 献］],font:zh-strong,size:9pt,pitch:16.55pt,weight:"bold",where:center,above:8pt,below:5pt,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:7.55pt)
  }
  let biography(title,bio)=if named and has(bio){
    {
      set image(width:25mm,height:35mm,fit:"contain")
      show figure.where(kind:image):f=>align(left,f.body)
      row(title,font:zh-strong,size:9pt,pitch:16.55pt,weight:"bold",above:8pt,sticky:true)
      set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:7.55pt,spacing:7.55pt,justify:true)
      bio
    }
  }
  biography([第一作者：],s("biography"))
  biography([通讯作者：],s("corresponding-bio"))
}
