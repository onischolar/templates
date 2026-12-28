#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

  show:oni-academic-defaults
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let pv(k)=if blind{""}else{g(k)}
  let aa=if blind{()}else{meta.authors}
  let zh=(..latin-serif,..zh-serif)
  let fangsong=(..latin-serif,..zh-fangsong)
  let ens=latin-serif
  let unit-rows=pv("author_units").split("\n")
  let rows=aa.enumerate().map(((i,a))=>{
    let v=unit-rows.at(i,default:"")
    if v!=""{v.split("｜").filter(s=>s!="")}else{a.affiliation_list.map(u=>u.name).filter(x=>x!="").dedup()}
  })
  let units=rows.flatten().dedup()
  let orgs=aa.map(a=>a.affiliation_list).flatten()
  let english-unit(u)={let a=orgs.find(x=>x.name==u and x.at("name_en",default:"")!="");if a==none{""}else{a.name_en}}
  let en-auth=pv("authors_en").split("\n")
  let en-units=pv("units_en").split("\n")
  let people(en:false)=aa.enumerate().map(((i,a))=>{
    let n=if en{en-auth.at(i,default:"")}else{a.name}
    let ids=rows.at(i).map(r=>str(units.position(x=>x==r)+1)).join(",")
    if n!=""{[ #n#if ids!="" and units.len()>1{super(ids)} ]}else{[]}
  }).filter(x=>x!=[]).join(if en{[, ]}else{[，]})
  let affiliations(en:false)={
    let data=units.enumerate().map(((i,u))=>{
      let supplied=en-units.at(i,default:"")
      let v=if en{if supplied!=""{supplied}else{english-unit(u)}}else{u}
      if v==""{[]}else if units.len()>1{[#(i + 1). #v]}else{[#v]}
    }).filter(x=>x!=[])
    if data.len()>0{[(#data.join(if en{[; ]}else{[；]}))]}else{[]}
  }
  let has(k)=k in slots and slots.at(k)!=[]
  let row(c,size:12pt,step:18pt,font:zh,w:"regular",centred:false,justify:false,after:0pt)=block(width:100%,below:after,{
    set text(font:font,size:size,weight:w,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:step - size,spacing:step - size,justify:justify)
    if centred{align(center,c)}else{c}
  })
  let field(n,value,size:12pt,step:18pt,font:zh,head:zh-sans)=if value not in ("",[],none){
    row([#text(n,font:head,weight:"bold")#value],size:size,step:step,font:font)
  }
  set document(title:meta.title,author:aa.map(a=>a.name))
  let heads=context{
    let n=here().page()
    if n==1{
      row([铀 矿 冶],size:9pt,step:13pt,centred:true)
      row([URANIUM MINING AND METALLURGY],size:9pt,step:11pt,font:ens,centred:true)
    }else{
      let r=if calc.even(n) and aa.len()>0{[#aa.first().name#if aa.len()>1{[，等]}：#meta.title]}else{[铀 矿 冶]}
      row(grid(columns:(20pt,1fr,20pt),align:(left,center,right),
        if calc.even(n){str(n)}else{[]},r,if calc.odd(n){str(n)}else{[]}),size:9pt,step:13pt)
    }
    if n==1{
      move(dy:12.25pt,line(length:100%,stroke:.75pt))
      place(top+left,dy:69.1pt,line(length:100%,stroke:1.5pt))
    }else{
      move(dy:if calc.even(n){2.7pt}else{1.5pt},line(length:100%,stroke:if calc.even(n){.75pt}else{.5pt}))
    }
  }
  let base=(paper:"a4",margin:(x:25mm,y:25.4mm),header:heads,footer:none,numbering:none,header-ascent:6mm)
  let front={
    if meta.title!=""{row(meta.title,size:22pt,step:30pt,font:zh-sans,w:"regular",centred:true,after:6pt)}
    if g("subtitle")!=""{row([——#g("subtitle")],size:22pt,step:30pt,font:zh-sans,centred:true)}
    if aa.len()>0{
      row(people(),size:10.5pt,step:16pt,font:zh,centred:true)
      if units.len()>0{row(affiliations(),size:10.5pt,step:16pt,centred:true)}
    }
    if has("abstract"){field([摘要：],slots.abstract,size:9pt,step:13.5pt,head:zh)}
    if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"),size:9pt,step:13.5pt,head:zh)}
    let tags=(("classification",[中图分类号：]),("document_code",[文献标识码：]),("manuscript_no",[文章编号：])).filter(((k,t))=>g(k)!="" and (not blind or k!="manuscript_no"))
    if tags.len()>0{row(tags.map(((k,t))=>[#t#g(k)]).join(h(.6em)),size:9pt,step:13.5pt)}
    field([DOI: ],pv("doi"),size:9pt,step:13.5pt,head:ens)
    if g("title_en")!=""{v(6pt);row([#g("title_en")#if g("subtitle_en")!=""{[: #g("subtitle_en")]}],size:14pt,step:22pt,font:ens,w:"bold",centred:true)}
    if pv("authors_en")!=""{row(people(en:true),size:10.5pt,step:14.5pt,font:ens,centred:true)}
    if pv("units_en")!="" or units.any(u=>english-unit(u)!=""){row(affiliations(en:true),size:7.5pt,step:11.5pt,font:ens,centred:true)}
    if has("abstract-en"){field([Abstract: ],slots.at("abstract-en"),size:9pt,step:13.5pt,font:ens,head:ens)}
    if meta.keywords_en_list.len()>0{field([Key words: ],meta.keywords_en_list.join("; "),size:9pt,step:13.5pt,font:ens,head:ens)}
    v(7pt)
  }
  let details={
    if not blind{
      let dates=(("received_date",[收稿日期：]),("revised_date",[修回日期：]),("accepted_date",[录用日期：])).filter(((k,t))=>g(k)!="")
      if dates.len()>0{row(dates.map(((k,t))=>[#t#g(k)]).join([；]),size:7.5pt,step:11pt)}
      field([基金项目：],g("funding"),size:7.5pt,step:11pt,head:zh)
      field([通信作者：],g("correspondence"),size:7.5pt,step:11pt,head:zh)
    }
  }
  set text(font:zh,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  set page(..base)
  front
  if not blind{place(bottom,float:true,clearance:4pt,details)}
  if not blind and has("biography"){
    footnote(numbering:_=>[],text(size:7.5pt,[作者简介：#slots.at("biography")]))
    counter(footnote).update(0)
  }
  set heading(numbering:(..xs)=>{
    let a=xs.pos()
    if a.len()<=3{a.map(str).join(".")}else{[（#a.last()）]}
  })
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt,font:zh-sans,weight:"bold")
  show heading.where(level:2):set text(size:10.5pt,font:zh-sans)
  show heading.where(level:3):set text(size:10.5pt,font:(..latin-serif,..zh-kai))
  set figure.caption(separator:h(.45em))
  show figure.caption:set text(size:9pt,font:zh-sans)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(center)
  let caption-text(c)={
    if c.has("text"){c.text}else if c.has("children"){c.children.map(caption-text).join()}else if c.has("body"){caption-text(c.body)}else{""}
  }
  let c_en=g("captions_en").split("\n").map(line=>line.split("｜")).filter(v=>v.len()==2)
  show figure.caption:cap=>{
    cap
    let en=c_en.find(p=>p.first()==caption-text(cap.body))
    if en!=none{
      linebreak()
      text(font:ens,size:9pt)[#if cap.kind==table{[Table]}else{[Fig.]} #context cap.counter.display(cap.numbering) #en.last()]
    }
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):f=>{
   let t=if f.body.func()==table{f.body}else if f.body.func()==[].func(){f.body.children.find(x=>x.func()==table)}else{none}
   if f.placement!=none or (t!=none and t.children.len()<=1+t.columns.len()*3){f}else{
     block(width:100%,breakable:true,{
       if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
       show block:set block(breakable:true)
       f.body
     })
   }
 }
  show math.equation.where(block:true):set math.equation(numbering:"（1）",number-align:right)
  show table:t=>{
    set text(size:7.5pt)
    let hd=t.children.at(0,default:none)
    if hd!=none and hd.func()==table.header and not t.children.any(c=>c.func()==table.hline){
      table(columns:t.at("columns"),stroke:none,
        table.header(table.hline(stroke:1pt),..hd.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  {
    show link:it=>if repr(it.dest).contains("oni-ref-"){highlight(fill:rgb("#fff799"),it)}else{it}
    let pieces=if slots.body.func()==[].func(){slots.body.children}else{(slots.body,)}
    let first=true
    let unlabeled=false
    for c in pieces{
      if first and c.func()==heading and c.depth==1{
        first=false
        if c.body in ([引言],[前言],[绪论],[Introduction]){unlabeled=true;{show heading: _=>[];labelled-heading(c,heading(c.body,numbering:none,outlined:false))}}else{c}
      }else if unlabeled and c.func()==heading{
        if c.depth==1{unlabeled=false;c}else{labelled-heading(c,heading(c.body,depth:c.depth,numbering:none))}
      }else{c}
    }
  }
  if has("appendix"){{
      let ap-content=slots.appendix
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
        show math.equation.where(block:true):set math.equation(numbering:n=>[(#ap-number(n))])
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
  if not blind and has("acknowledgements"){field([致谢：],slots.acknowledgements,size:9pt,step:13pt)}
  if slots.bibliography not in (none,[]){
    block(above:5pt,below:4pt,sticky:true,row([参考文献],size:10.5pt,step:15pt,font:zh-sans,w:"bold"))
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    let bb=slots.bib_entries
    let tr=g("reference_translation").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2)
    let body=slots.bibliography
    if tr.len()>0 and bb.len()>0{
      let translated=bb.map(e=>{
          let pair=tr.find(k=>k.first()==e.key)
          if e.lang=="zh" and pair!=none{e.insert("body",[#e.body [#text(pair.last(),font:ens)]])}
          e
        })
      body=(slots.at("bib_manual", default: []) + oni-bib-default(mode:"grid",entries:translated))
    }
    render-bib(body,size:9pt,leading:4.5pt,entry-spacing:4.5pt)
  }
}
