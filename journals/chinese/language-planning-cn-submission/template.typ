#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],(), "")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name)).dedup(key:u=>u.name)
  let names=authors.map(a=>a.name).join("　")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:center+bottom,footer-descent:15pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.5pt,spacing:6.5pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,pos:left,bold:false,above:2pt,below:2pt,sticky:false)=block(
    width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(5pt,17pt-size),spacing:6.5pt,justify:pos==left)
      align(pos,c)
    }
  )
  set footnote.entry(separator:line(length:40mm,stroke:.4pt),clearance:11pt,gap:4pt,indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  let note-meta=if named and has(g("funding")){[基金项目：#g("funding")]}else{none}
  show footnote.entry:e=>if has(note-meta) and e.note.body==note-meta {e}
  row([#meta.title#if has(note-meta){footnote(numbering:_=>"",note-meta);counter(footnote).update(0)}],
    size:18pt,font:zh-strong,pos:center,bold:true,above:9pt,below:10pt,sticky:true)
  if has(g("subtitle")){row([——#g("subtitle")],size:14pt,font:zh-serif,pos:center,below:8pt,sticky:true)}
  if authors.len()>0{row(names,size:12pt,font:zh-kai,pos:center,below:12pt)}
  if has(s("abstract")){row([#text(font:zh-strong,weight:"bold")[〖摘要〗]#s("abstract")],size:10.5pt)}
  if meta.keywords_list.len()>0{
    row([#text(font:zh-strong,weight:"bold")[〖关键词〗]#meta.keywords_list.join("；")],size:10.5pt,below:10pt)
  }
  let hn(..nums)={
    let a=nums.pos()
    if a.len()==1{[#numbering("一",a.first())、]}
    else if a.len()==2{[#a.last(). ]}
    else if a.len()==3{[（#a.last()）]}
    else{[#a.last()）]}
  }
  set heading(numbering:hn)
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading.where(level:4):set text(font:zh-serif,weight:"regular")
  show heading:set block(sticky:true,above:9pt,below:6.5pt)
  show heading:set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt,justify:false)
  set figure(numbering:"1",gap:5pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:.5pt,align:(x,y)=>if y==0{center+top}else{left+top},inset:(x:4pt,y:3pt))
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:end)
  let circ(i)=if i<=50 {numbering("①",i)}else{
    box(stroke:.4pt,radius:50%,inset:.8pt,text(size:.65em,str(i)))
  }
  let nc=counter("language-planning-notes")
  let dest(i)=label("language-planning-note-"+str(i))
  let collect(n)={
    nc.step()
    context{
      let i=nc.get().first()
      [#metadata((i,n.body)) <lp-note>#super(link(dest(i),circ(i)))]
    }
  }
  {
    show footnote:n=>collect(n)
    if has(s("body")){
      show heading.where(level:1):h=>context {
        let first=query(heading.where(level:1)).first(default:none)
        if h.body==[引言] and first!=none and h.location()==first.location(){counter(heading).update(0)}else{h}
      }
      s("body")
    }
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
    if named and has(s("acknowledgements")){row([致谢：#s("acknowledgements")],above:5pt)}
  }
  context{
    let notes=query(<lp-note>).sorted(key:n=>n.value.first())
    if notes.len()>0{
      row([注释：],font:zh-strong,bold:true,above:8pt,below:5pt,sticky:true)
      set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:1.3em,leading:6pt,spacing:6pt,justify:false)
      for n in notes{
        let (i,b)=n.value
        par([#metadata(none)#dest(i)#link(n.location(),circ(i))#h(.35em)#b])
      }
    }
  }
  if has(s("bibliography")){
    row([参考文献：],font:zh-strong,bold:true,above:8pt,below:5pt,sticky:true)
    let entries=slots.at("bib_entries",default:())
    let corrections=g("reference_text").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and has(x.last()))
    if corrections.len()>0 and entries.len()>0{
      let items=entries.map(e=>{
        let c=corrections.find(x=>x.first()==e.key)
        if c!=none{e.insert("body",if e.label==none{[#text("［"+str(e.index)+"］")#text(c.last())]}else{text(c.last())})}
        e
      })
      render-bib(s("bib_manual"),size:9pt,leading:5.5pt)
      set text(size:9pt)
      set par(first-line-indent:0pt,justify:false)
      oni-bib-default(mode:"hanging",entries:items,leading:5.5pt)
    }else{render-bib(s("bibliography"),size:9pt,leading:5.5pt,hanging-indent:16pt)}
  }
  if named and units.len()>0{
    let affiliations=authors.map(a=>{
      let u=a.affiliation_list.map(x=>x.name).filter(has).dedup()
      if u.len()>0{[#if units.len()>1{[#a.name：]}#u.join("；")]}
    }).filter(has).dedup()
    if affiliations.len()>0{row([（作者单位：#affiliations.join([；])）],size:9pt,pos:right,above:8pt)}
  }
  if named and has(g("author_bio")){row([作者简介：#g("author_bio")],size:9pt)}
  if named and has(g("contact_details")){row([联系方式：#g("contact_details")],size:9pt)}
}
