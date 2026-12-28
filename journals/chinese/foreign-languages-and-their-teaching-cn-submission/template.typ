#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let get(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let sl(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,[], "",[ ])
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let idx(u)=str(units.position(x=>x==u)+1)
  let translated(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ns=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(idx)
    if ok(n){[#n#if units.len()>1 and ns.len()>0{super(ns.join(","))}]}
  }).filter(ok).join(if en{", "}else{[ #h(.6em)]})
  let addresses(en:false)={
    let items=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#idx(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if items.len()>0{[(#items.join(if en{[; ]}else{[；]}))]}
  }
  let row(c,fs:10.5pt,pitch:16pt,font:zh-serif,weight:"regular",at:left,above:0pt,below:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:72pt,top:72pt,bottom:72pt),numbering:"1",number-align:center)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:6.5pt,spacing:6.5pt,justify:true)
  show link:set text(fill:black)
  set heading(numbering:(..ns)=>{
    let ns=ns.pos()
    ns.map(str).join(".")+if ns.len()==1{"."}else{""}
  })
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:6.5pt,spacing:6.5pt)
  show heading:set block(sticky:true,above:6.5pt,below:6.5pt)
  set math.equation(numbering:"(1)")
  set figure.caption(separator:h(.5em))
  show figure:set block(above:6.5pt,below:6.5pt)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set table(align:center+top,inset:(x:4pt,y:3pt),stroke:none)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not h.children.any(x=>x.func()==table.hline or x.func()==table.vline) and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
      table(columns:t.columns,align:t.at("align",default:center+top),inset:t.at("inset",default:(x:4pt,y:3pt)),stroke:none,
        table.header(table.hline(stroke:.8pt),..h.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  row([#meta.title#if named and ok(get("funding")){super("*")}],fs:16pt,pitch:23pt,font:zh-strong,weight:"bold",at:center,below:12pt)
  row(names(),fs:12pt,pitch:20pt,font:zh-kai,at:center)
  row(addresses(),fs:9pt,pitch:14pt,at:center,below:10pt)
  if named and (get("funding"),get("author_bio")).any(ok){
    place(bottom,float:true,clearance:12pt,{
      line(length:25%,stroke:.4pt)
      if ok(get("funding")){row([#text("*")基金项目：#get("funding")],fs:8pt,pitch:13pt)}
      if ok(get("author_bio")){row([作者简介：#get("author_bio")],fs:8pt,pitch:13pt)}
    })
  }
  if ok(sl("abstract")){row([#text(font:zh-strong)[摘要：]#sl("abstract")],fs:10.5pt,pitch:16pt,font:zh-fangsong)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],fs:10.5pt,pitch:16pt,font:zh-fangsong)}
  if (get("classification"),get("document_code")).any(ok){
    row((if ok(get("classification")){[中图分类号：#get("classification")]}else{[]},if ok(get("document_code")){[文献标识码：#get("document_code")]}else{[]}).filter(ok).join(h(2em)),fs:9pt,pitch:14pt,at:center,above:6pt,below:10pt)
  }
  sl("body")
  if ok(sl("appendix")){{
      let ap-content=sl("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
  if named and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")])}
  if ok(sl("bibliography")){
    block(sticky:true,row([参考文献：],fs:10.5pt,pitch:16pt,font:zh-strong,above:10pt,below:6pt))
    let manual=slots.at("bib_manual",default:none)
    if ok(manual){render-bib(manual,size:9pt,leading:5pt)}
    // The journal's author-year in-text citations use a separately numbered
    // bibliography, with foreign-language references preceding Chinese.
    let entries=slots.bib_entries
    let numeric=entries.any(e=>e.label!=none)
    let sorted=if numeric{entries}else{entries.filter(e=>e.lang!="zh")+entries.filter(e=>e.lang=="zh")}
    let numbered=sorted.enumerate().map(((i,e))=>{if not numeric{e.insert("label",[#text("["+str(i+1)+"]")])};e})
    set text(font:zh-serif,size:9pt)
    oni-bib-default(entries:numbered,leading:5pt)
  }
  if ok(get("title_en")){block(sticky:true,row(get("title_en"),fs:12pt,pitch:18pt,font:latin-serif,weight:"bold",at:center,above:12pt))}
  if ok(names(en:true)){row(names(en:true),fs:10.5pt,pitch:16pt,font:latin-serif,at:center)}
  if ok(addresses(en:true)){row(addresses(en:true),fs:9pt,pitch:14pt,font:latin-serif,at:center)}
  if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:10.5pt,pitch:16pt,font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],fs:10.5pt,pitch:16pt,font:latin-serif)}
}
