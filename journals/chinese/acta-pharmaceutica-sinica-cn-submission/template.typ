#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let g(k)=meta.at(k,default:"")
  let sl(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let records=au.map(a=>a.affiliation_list).flatten()
  let units=records.map(u=>u.name).filter(has).dedup()
  let tr(u)=records.find(a=>a.name==u and has(a.at("name_en",default:none)))
  let number(u)=str(units.position(x=>x==u)+1)
  let authors(en:false)=au.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let nums=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or tr(u)!=none)).dedup().map(number)
    if has(n){[#n#if units.len()>1 and nums.len()>0{super(nums.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(has).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let rows=units.filter(u=>not en or tr(u)!=none).map(u=>[#if units.len()>1{[#number(u). ]}#if en{tr(u).name_en}else{u}])
    if rows.len()>0{[(#rows.join(if en{[; ]}else{[；]}))]}
  }
  let pitch=18pt
  let row(c,font:zh-serif,weight:"regular",style:"normal",where:left,indent:0pt,
    above:0pt,below:6pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:12pt,weight:weight,style:style,top-edge:12pt,bottom-edge:0pt)
      set par(first-line-indent:indent,leading:6pt,spacing:6pt,justify:where==left)
      align(where,c)
    })
  }
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:6pt,spacing:6pt,justify:true)
  let notes=(
    if has(g("received")){[收稿日期：#g("received")]}else{[]},
    if has(g("revised")){[修回日期：#g("revised")]}else{[]},
    if named and has(g("funding")){[基金项目：#g("funding")]}else{[]},
    if named and has(g("correspondence")){[\*通讯作者：#g("correspondence")]}else{[]},
    if has(g("doi")){[DOI: #g("doi")]}else{[]}
  ).filter(has)
  if notes.len()>0{
    place(bottom,float:true,clearance:12pt,{
      line(length:40%,stroke:.5pt)
      for n in notes{row(n)}
    })
  }
  row(meta.title,font:zh-strong,weight:"bold",where:center,below:18pt,sticky:true)
  row(authors(),font:zh-fangsong,where:center,below:12pt,sticky:true)
  row(addresses(),where:center,below:12pt,sticky:true)
  if has(sl("abstract")){row([#text(font:zh-strong,weight:"bold")[摘要　]#sl("abstract")],indent:24pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词　]#meta.keywords_list.join("；")],indent:24pt)}
  let info=(("classification","中图分类号"),("document_code","文献标识码"),("article_number","文章编号")).filter(p=>has(g(p.first())))
  if info.len()>0{row(info.map(((k,n))=>[#strong[#n　]#g(k)]).join(h(1em)),indent:24pt)}
  row(g("title_en"),font:latin-serif,weight:"bold",where:center,above:12pt,below:12pt,sticky:true)
  row(authors(en:true),font:latin-serif,where:center,below:12pt,sticky:true)
  row(addresses(en:true),font:latin-serif,style:"italic",where:center,below:12pt,sticky:true)
  if has(sl("abstract-en")){row([#strong[Abstract　]#sl("abstract-en")],font:latin-serif,indent:24pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words　]#meta.keywords_en_list.join("; ")],font:latin-serif,indent:24pt)}
  v(12pt)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  set math.equation(numbering:"(1)",number-align:end)
  set footnote.entry(separator:line(length:40%,stroke:.5pt),clearance:12pt,gap:6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  let cn=g("article_type")=="review"
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  set figure(gap:6pt)
  set figure.caption(separator:h(.7em))
  show figure.caption:set text(font:if cn{zh-serif}else{latin-serif},size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(left,context{
    if cn{c}else{
      let prefix=if c.position==top{[Table]}else{[Figure]}
      [#strong[#prefix #numbering(c.numbering,..c.counter.get())] #c.body]
    }
  }))
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table.cell:set text(font:if cn{zh-serif}else{latin-serif},size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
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
  if has(sl("appendix")){render-appendix(sl("appendix"), bare:{heading(numbering:none)[附录]})}
  if named and has(sl("acknowledgements")){row([#strong[致谢　]#sl("acknowledgements")])}
  if named and has(g("author_contributions")){row([#strong[作者贡献　]#g("author_contributions")])}
  if named and has(g("conflict")){row([#strong[利益冲突　]#g("conflict")])}
  if has(sl("bibliography")){
    row([References],font:latin-serif,weight:"bold",sticky:true)
    if has(g("reference_entries")) and slots.bib_entries.len()>0{
      let fixes=g("reference_entries").split("\n").map(l=>l.split("｜")).filter(p=>p.len()==2 and has(p.last()))
      let entries=slots.bib_entries.map(e=>{
        let f=fixes.find(p=>p.first()==e.key)
        if f!=none{e.body=text(f.last())}
        e
      })
      let manual=sl("bib_manual")
      if has(manual){render-bib(manual,size:12pt,leading:6pt)}
      render-bib(oni-bib-default(entries:entries),size:12pt,leading:6pt)
    }else{render-bib(sl("bibliography"),size:12pt,leading:6pt)}
  }
}
