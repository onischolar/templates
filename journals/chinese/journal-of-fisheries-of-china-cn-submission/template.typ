#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let meta = {
    let out = meta
    if meta.is_blind {
      for (key, safe) in (("author_consent","anonymous_author_consent"), ("ethics","anonymous_ethics"),) { out.insert(key, meta.at(safe, default: "")) }
    }
    out
  }
  show:oni-academic-defaults
  let p(x)=x not in (none,[],[ ],"")
  let get(k)=meta.at(k,default:none)
  let slot(k)=slots.at(k,default:[])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let raw=au.map(a=>a.affiliation_list).flatten()
  let units=raw.map(u=>u.name).filter(p).dedup()
  let en-unit(u)={
    let hit=raw.find(a=>a.name==u and p(a.at("name_en",default:none)))
    if hit!=none{hit.name_en}
  }
  let ca=au.filter(a=>a.at("corresponding",default:false)).slice(0,calc.min(2,au.filter(a=>a.at("corresponding",default:false)).len()))
  
  let author(a,en:false)={
    let n=if en{a.name_en}else if a.name.match(regex("^\\p{Han}{2}$"))!=none{a.name.clusters().join("　")}else{a.name}
    let ids=a.affiliation_list.map(x=>x.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>x==y)+1))
    let star=if a in ca{if ca.position(x=>x==a)==0{"*"}else{"**"}}else{""}
    [#n#if p(star) or (units.len()>1 and ids.len()>0){super((if units.len()>1{ids.join(",")}else{""})+star)}]
  }
  let full(w,font:zh-serif,size:10.5pt,pitch:15.6pt,where:left,weight:"regular",above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:where==left)
    align(where,w)
  })
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(x:54pt,y:72pt),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  set footnote(numbering:"1")
  set footnote.entry(gap:3pt,clearance:12pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let field(k,l)=if p(get(k)){full([#strong[#l：] #get(k)],size:10.5pt,pitch:15.75pt,below:7pt)}
  let submission=(("importance","研究重要性"),("overlap","内容重叠"),("author_consent","作者同意"),("originality","原创声明"),("special_issue","专集名称"))
  if submission.any(((k,l))=>p(get(k))) or (named and p(get("reviewers"))){
    full([投稿说明],font:zh-strong,size:14pt,pitch:20pt,where:center,below:14pt)
    for (k,l) in submission{field(k,l)}
    if named{field("reviewers","建议审稿人")}
    pagebreak(weak:true)
  }
  if named{
    full([论文信息页],font:zh-strong,size:14pt,pitch:20pt,where:center,below:14pt)
    full(meta.title,font:zh-strong,size:14pt,pitch:20pt,where:center,below:14pt)
    if au.len()>0{
      full(au.map(a=>author(a)).join("　"),where:center,below:7pt)
      if units.len()>0{full([(#units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#u]).join([；#linebreak()]))],where:center,below:14pt)}
    }
    field("first_bio","第一作者简介")
    field("contact","通信作者及邮箱")
    field("phone","通信电话")
    field("funding","基金资助")
    v(1fr)
    context{
      let figures=query(figure.where(kind:image)).len()
      let tables=query(figure.where(kind:table)).len()
      if p(get("word_count")){field("word_count","论文字数")}
      full([图：#figures 幅　表：#tables 张],pitch:15.75pt)
    }
    pagebreak(weak:true)
  }
  full(meta.title,font:zh-strong,size:22pt,pitch:33pt,where:center,below:14pt)
  if au.len()>0{
    full(au.map(a=>author(a)).join("　"),size:14pt,pitch:21pt,where:center,below:6pt)
    if units.len()>0{full([(#units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#u]).join([；#linebreak()]))],pitch:15.75pt,where:center,below:12pt)}
  }
  if p(slot("abstract")){full([#strong[摘要：]#slot("abstract")],pitch:15.75pt,below:6pt)}
  if meta.keywords_list.len()>0{full([#strong[关键词：]#meta.keywords_list.join("；")],pitch:15.75pt,below:8pt)}
  let rawbody=slot("body")
  let first-heading=rawbody.fields().at("children",default:(rawbody,)).find(x=>x.func()==heading and x.at("depth",default:0)==1)
  let unnumbered-intro=first-heading!=none and first-heading.body in ([引言],[前言],[绪论],[Introduction])
  let notes=block(width:100%,{
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    if p(get("received")) or p(get("revised")){[#if p(get("received")){[收稿日期：#get("received")]}#if p(get("revised")){[　修回日期：#get("revised")]}];linebreak()}
    if named and p(get("funding")){[资助项目：#get("funding")];linebreak()}
    if named and p(get("first_bio")){[第一作者：#get("first_bio")];linebreak()}
    if named and p(get("contact")){[通信作者：#get("contact")]}
  })
  context {if p(get("received")) or p(get("revised")) or (named and ("funding","first_bio","contact").any(k=>p(get(k)))){
    if measure(notes,width:487.28pt).height < 350pt{place(bottom,float:true,clearance:12pt,block(width:100%,{line(length:35%,stroke:.5pt);notes}))}else{notes}
  }}

  set heading(numbering:(..args)=>{
    let ns=args.pos()
    if ns.len()>0 and unnumbered-intro{ns.at(0) -= 1};if ns.len()<=2 and ns.first()>0{ns.map(str).join(".")}else{none}
  })
  show heading.where(level:1).or(heading.where(level:2)):set block(sticky:true,above:5.25pt,below:5.25pt)
  show heading.where(level:1).or(heading.where(level:2)):set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-serif,size:12pt,weight:"regular")
  show heading.where(level:3):set text(font:zh-kai,size:10.5pt,weight:"regular")
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"regular")
  show figure.caption.where(kind:table):set text(font:zh-strong,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,c))
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):t=>if t.body.func()==align{
        block(width:100%,text(size:7.5pt/.85,t))
      }else{
        context align(center,text(font:latin-serif,size:9pt,weight:"bold")[Fig. #if c.numbering!=none{c.counter.display(c.numbering)} #t.body])
        parbreak()
      }
      c
    }
    set figure(gap:4pt)
    set block(width:100%,above:8pt,below:8pt)
    f
  }
  show figure.where(kind:table):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    let t=parts.first()
    if f.caption==none or t.func()!=table{f}
    else{
      let tail=parts.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let eng={show block:b=>if b.body.func()!=align{[Tab. #no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{text(size:7.5pt,b)};tail}
      let head=block(width:100%,sticky:true,above:7pt,below:5pt,{f.caption;if eng!=[]{full(eng,font:latin-serif,size:9pt,pitch:13pt,where:center,weight:"bold")}})
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:6pt,block(width:100%,breakable:false,{head;t;note}))}
      else{show block:set block(breakable:true);head;t;note;v(7pt)}
    }
  }
  set table(stroke:none,align:left+top,inset:(x:2.3pt,y:2pt))
  show table:set text(size:7.5pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  set math.equation(numbering:"(1)",number-align:end)
  show heading.where(level:3):it=>text(font:zh-kai,weight:"regular",it.body) + h(2em)
  oni-run-in-headings(rawbody,levels:(3,))
  if p(get("ethics")){full([#strong[动物伦理：]#get("ethics")],pitch:15.75pt,above:6pt)}
  if p(slot("appendix")){{
      let ap-content=slot("appendix")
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
        oni-run-in-headings(run.join(),levels:(3,))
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
  if named and p(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  let manual=(slots.at("bib_manual", default: none))
  if p(manual) or slots.bib_entries.len()>0{
    block(width:100%,sticky:true,above:8pt,below:15.75pt,align(center,text(font:zh-strong,size:10.5pt)[参考文献]))
    let tr=(:)
    if p(get("translated_refs")){for ln in get("translated_refs").split("\n"){let v=ln.split("=");if v.len()>1 and v.first()!=""{tr.insert(v.first(),v.slice(1).join("="))}}}
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
    for e in slots.bib_entries{
      grid(columns:(2.4em,1fr),column-gutter:.3em,align:left+top,
        if e.label!=none{e.label}else{[]},{
          [#par([#e.body#if e.lang=="zh" and p(tr.at(e.key,default:none)){[ #linebreak()#text(font:latin-serif,tr.at(e.key))] }])#if e.target!=none{label(e.target)}]
        })
    }
    if p(manual){set par(hanging-indent:20pt);render-bib(manual,size:10.5pt,leading:5.25pt,entry-spacing:5.25pt)}
  }


  if p(get("title_en")) or p(slot("abstract-en")) or meta.keywords_en_list.len()>0{
    v(12pt)
    if p(get("title_en")){full(get("title_en"),font:latin-serif,size:22pt,pitch:26pt,where:center,weight:"bold",below:12pt,sticky:true)}
    let ena=au.filter(a=>p(a.at("name_en",default:none)))
    if ena.len()>0{full(ena.map(a=>author(a,en:true)).join("　"),font:latin-serif,size:10.5pt,pitch:15.75pt,where:center,below:6pt,sticky:true)}
    if units.any(u=>p(en-unit(u))){full([(#units.enumerate().filter(((i,u))=>p(en-unit(u))).map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#en-unit(u)]).join([;#linebreak()]))],font:latin-serif,pitch:15.75pt,where:center,below:12pt,sticky:true)}
    if p(slot("abstract-en")){full([#strong[Abstract:] #slot("abstract-en")],font:latin-serif,size:10.5pt,pitch:12.1pt,below:6pt)}
    if meta.keywords_en_list.len()>0{full([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,pitch:12.1pt,below:6pt)}
    if named and p(get("contact_en")){full([#strong[Corresponding author:] #get("contact_en")],font:latin-serif,pitch:12.1pt)}
    if named and p(get("funding_en")){full([#strong[Funding projects:] #get("funding_en")],font:latin-serif,pitch:12.1pt)}
  }
}
