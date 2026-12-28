#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw=authors.map(a=>a.affiliation_list).flatten()
  let units=raw.map(a=>a.name).filter(ok).dedup()
  let translated(u)={
    let a=raw.find(x=>x.name==u and ok(x.at("name_en",default:none)))
    if a!=none{a.name_en}
  }
  let name(a,en:false)={
    let nm=if en{a.at("name_en",default:"")}else{a.name}
    let u=a.affiliation_list.map(x=>x.name).filter(x=>x in units).dedup()
    let nums=u.map(x=>str(units.position(y=>y==x)+1))
    [#nm#if units.len()>1 and nums.len()>0{super(nums.join(","))}
    #if a.at("corresponding",default:false){super("*")}]
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:25mm,bottom:28mm,x:25mm),
    numbering:"1",number-align:center+bottom,footer-descent:40%)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:7pt,spacing:7pt)
  let row(c,font:zh-serif,fs:11pt,where:left,weight:"regular")=block(width:100%,{
    set text(font:font,size:fs,weight:weight)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:where==left)
    align(where,c)
  })
  row(meta.title,font:zh-strong,fs:18pt,weight:"bold",where:center)
  if authors.len()>0{
    row(authors.map(a=>name(a)).join("，"),fs:12pt,where:center)
  }
  if units.len()>0{
    row(units.enumerate().map(((i,u))=>[
      （#if units.len()>1{[#(i+1). ]}#u）
    ]).join(linebreak()),where:center)
  }
  if ok(s("abstract")){row([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if ok(g("title_en")){
    v(5pt)
    row(g("title_en"),font:latin-serif,fs:15pt,where:center,weight:"bold")
  }
  let en=authors.filter(a=>ok(a.at("name_en",default:none)))
  if en.len()>0{row(en.map(a=>name(a,en:true)).join(", "),font:latin-serif,where:center)}
  if units.any(u=>ok(translated(u))){
    row(units.enumerate().filter(((i,u))=>ok(translated(u))).map(((i,u))=>[
      (#if units.len()>1{[#(i+1). ]}#translated(u))
    ]).join(linebreak()),font:latin-serif,where:center)
  }
  if ok(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  if not meta.is_blind and (ok(g("received")) or ok(g("funding")) or ok(g("bios"))){
    place(bottom,float:true,clearance:16pt,block(width:100%,{
      line(length:40%,stroke:.5pt)
      if ok(g("received")){row([#strong[收稿日期：]#g("received")],fs:9pt)}
      if ok(g("funding")){row([#strong[基金项目：]#g("funding")],fs:9pt)}
      if ok(g("bios")){row([#strong[作者简介：]#g("bios")],fs:9pt)}
    }))
  }
  set footnote(numbering:"①")
  set footnote.entry(clearance:14pt,gap:4pt,separator:line(length:35%,stroke:.5pt))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set heading(numbering:"1.1.1")
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
  show heading:set block(sticky:true,above:9pt,below:7pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:10pt,below:10pt)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set figure(gap:6pt)
  show figure.caption:set align(center)
  show figure.caption.where(kind:table):set block(sticky:true)
  // The editor specifies a three-rule table. Leave actual native repeated heads to the engine.
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:end)
  s("body")
  if ok(s("appendix")){
    let appendix-content = s("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if not meta.is_blind and ok(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if ok(s("bibliography")) or slots.bib_entries.len()>0{
    heading(numbering:none)[参考文献]
    let corrected=(:)
    for ln in g("reference_override").split("\n"){
      let q=ln.split("=")
      if q.len()>1 and q.first()!=""{corrected.insert(q.first(),q.slice(1).join("="))}
    }
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
    if corrected.len()>0 and slots.bib_entries.len()>0{
      slots.at("bib_manual",default:none)
      for e in slots.bib_entries{
        grid(columns:(2em,1fr),column-gutter:4pt,align:left+top,
          if e.label!=none{e.label}else{[]},
          [#par(corrected.at(e.key,default:e.body))#if e.target!=none{label(e.target)}])
      }
    }else{
      render-bib(slots.bibliography,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt)
    }
  }
  if not meta.is_blind and ok(g("contact")){
    v(8pt)
    row([#strong[联系方式：]#g("contact")],fs:10.5pt)
  }
}
