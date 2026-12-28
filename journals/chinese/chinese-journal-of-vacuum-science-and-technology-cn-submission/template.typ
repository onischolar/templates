#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let records=au.map(a=>a.affiliation_list).flatten()
  let units=records.map(u=>u.name).filter(has).dedup()
  let corresponding=if named{
    au.find(a=>a.at("corresponding",default:false))
  }else{none}
  let en-unit(n)={
    let x=records.find(u=>u.name==n and has(u.at("name_en",default:none)))
    if x!=none{x.name_en}
  }
  let author(a,en:false)={
    let n=if en{a.name_en}else{a.name}
    let idx=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    let nums=idx.join(",")
    let mark=nums+(if corresponding!=none and a==corresponding{"*"}else{""})
    [#n#if has(mark){super(mark)}]
  }
  let centered(c,font:zh-serif,size:10.5pt,style:"normal",weight:"regular",pitch:23.4pt,above:0pt,below:auto)={
    block(width:100%,sticky:true,above:above,below:if below==auto {pitch - size}else{below},{
      set text(font:font,size:size,style:style,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size)
      align(center,c)
    })
  }
  let paragraph(c,font:zh-serif,size:10.5pt,pitch:23.4pt,weight:"regular")={
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:true)
    c
    parbreak()
  }
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(x:56.7pt,top:113.5pt,bottom:56.7pt),
    columns:2, header-ascent:0pt,
    header:{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt)
      grid(columns:(91pt,1fr,91pt),align:(left,center,right),
        [#if has(g("volume")){[第#g("volume")卷]} #if has(g("issue")){[第#g("issue")期]}],
        [真　空　科　学　与　技　术　学　报],[],
        [#if has(g("year")){[#g("year")年]} #if has(g("month")){[#g("month")月]}],
        text(font:latin-serif,[CHINESE JOURNAL OF VACUUM SCIENCE AND TECHNOLOGY]),[])
      line(length:100%,stroke:.45pt)
    })
  set columns(gutter:21.25pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  let front={
    v(35pt)
    centered(meta.title,font:zh-strong,size:22pt,weight:"bold",above:0pt,below:34pt,pitch:30pt)
    if au.len()>0{centered(au.map(a=>author(a)).join("　"),font:zh-kai,pitch:16pt)}
    for (i,u) in units.enumerate(){
      centered([#if i==0{[(]}#(i+1). #u#if i+1==units.len(){[)]}else{[；]}],pitch:16pt)
    }
    if has(g("title_en")){centered(g("title_en"),font:latin-serif,size:14pt,weight:"bold",above:30pt,below:17pt,pitch:20pt)}
    let eng=au.filter(a=>has(a.at("name_en",default:none)))
    if eng.len()>0{centered(eng.map(a=>author(a,en:true)).join(", "),font:latin-serif,pitch:16pt)}
    let english-units=units.enumerate().filter(((i,u))=>has(en-unit(u)))
    for (j,(i,u)) in english-units.enumerate(){
      centered([#if j==0{[(]}#(i+1). #en-unit(u)#if j+1==english-units.len(){[)]}else{[;]}],
        font:latin-serif,style:"italic",pitch:16pt)
    }
    if has(s("abstract-en")){block(above:18pt,{paragraph([#h(2em)#strong[Abstract]#h(1em)#s("abstract-en")],font:latin-serif,pitch:16pt)})}
    if meta.keywords_en_list.len()>0{paragraph([#h(2em)#strong[Keywords]#h(1em)#meta.keywords_en_list.join(", ")],font:latin-serif,pitch:16pt)}
    if has(s("abstract")){block(above:8pt,{paragraph([#h(2em)#text(font:zh-strong)[摘要]#h(1em)#s("abstract")],size:9pt,pitch:14.5pt)})}
    if meta.keywords_list.len()>0{paragraph([#h(2em)#text(font:zh-strong)[关键词]#h(1em)#meta.keywords_list.join("　")],pitch:16pt)}
    let marks=(
      if has(g("clc")){[中图分类号：#g("clc")]}else{[]},
      if has(g("document_code")){[文献标识码：#g("document_code")]}else{[]},
      if has(g("doi")){text(font:latin-serif,weight:"bold",[doi:#g("doi")])}else{[]}
    ).filter(has)
    if marks.len()>0{paragraph([#h(2em)#marks.join(h(2em))],pitch:16pt)}
  }
  place(top,scope:"parent",float:true,clearance:20pt,front)
  let notes=(
    if has(g("received")){[收稿日期：#g("received")]}else{[]},
    if named and has(g("funding")){[基金项目：#g("funding")]}else{[]},
    if named and has(g("correspondence")){[\*联系人：#g("correspondence")]}else{[]}
  ).filter(has)
  if notes.len()>0{
    place(bottom,float:true,clearance:10pt,{
      line(length:60%,stroke:.5pt)
      for v in notes{paragraph(v,size:9pt,pitch:16.5pt)}
    })
  }
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"regular")
  show heading.where(level:2):set text(font:zh-strong,weight:"regular")
  show heading:set block(sticky:true,above:5.5pt,below:5.5pt)
  set footnote.entry(clearance:12pt,gap:3pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:5.5pt,below:5.5pt)
  set figure(gap:4pt)
  show figure.where(kind:table):set figure(gap:6pt)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"regular",top-edge:9pt,bottom-edge:0pt)
  show figure.caption.where(kind:table):set text(font:zh-strong)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.where(scope:"column"):f=>{place.flush();f}
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):t=>if t.body.func()==align{t}else{
        context align(center,text(font:latin-serif)[Fig.#numbering(c.numbering,..c.counter.get()) #t.body])
        parbreak()
      }
      align(center,c)
    }
    f
  }
  show figure.where(kind:table):f=>{
    let parts=f.body.at("children",default:())
    let bilingual=f.caption!=none and parts.len()==2 and parts.first().func()==table
    show block.where(above:.35em):it=>if not bilingual or it.body.func()==align{it}
    show figure.caption.where(position:top):c=>block(width:100%,sticky:true,align(center,{
      c
      if bilingual{
        show block.where(above:.35em):it=>if it.body.func()!=align{
          context align(center,text(font:latin-serif)[Tab.#numbering(c.numbering,..c.counter.get()) #it.body])
        }
        parts.last()
      }
    }))
    f
  }
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)",number-align:end)
  s("body")
  if has(s("appendix")){{
      let ap-content=s("appendix")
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
  if named and has(s("acknowledgements")){paragraph([#strong[致谢：]#s("acknowledgements")])}
  if has(s("bibliography")){
    block(width:100%,sticky:true,above:8pt,below:5.5pt,align(center,text(font:zh-strong,size:10.5pt,[参 考 文 献])))
    if (has(g("translated_refs")) or has(g("reference_text"))) and slots.bib_entries.len()>0{
      let tr=(:)
      for ln in g("translated_refs").split("\n"){
        let p=ln.split("=")
        if p.len()>1 and p.first()!=""{tr.insert(p.first(),p.slice(1).join("="))}
      }
      let corrections=g("reference_text").split("\n").map(ln=>ln.split("｜")).filter(p=>p.len()==2 and has(p.last()))
      let entries=slots.bib_entries.map(e=>{
        let fix=corrections.find(p=>p.first()==e.key)
        if fix!=none{e.body=text(fix.last())}
        let trans=tr.at(e.key,default:none)
        if has(trans){e.body=[#text(font:latin-serif,trans) (#e.body (in Chinese))]}
        e
      })
      let manual=slots.at("bib_manual",default:none)
      if has(manual){render-bib(manual,size:9pt,leading:5.5pt)}
      render-bib(oni-bib-default(entries:entries),size:9pt,leading:5.5pt)
    }else{render-bib(s("bibliography"),size:9pt,leading:5.5pt)}
  }
}
