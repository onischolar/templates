#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the manuscript's original semantic heading label when replacing its printed title.
  let tagged-h(old, hd) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { hd } else { [#hd#tag] }
  }

  let g(k)=meta.at(k,default:"")
  let has(k)=k in slots
  let people=if meta.is_blind{()}else{meta.authors.map(p=>p.name)}
  let cn=latin-serif+zh-serif
  let sans=zh-sans+latin-serif
  let sheet=(paper:"a4",margin:(left:75.65pt,right:75.65pt,top:66pt,bottom:66pt))
  let next()=pagebreak(weak:true)
  let centered(t,n,f:sans,w:"bold")=align(center,block(width:100%,{
    set par(first-line-indent:0pt,spacing:0pt,leading:4pt,justify:false)
    text(t,font:f,size:n,weight:w,top-edge:1em,bottom-edge:0pt)
  }))
  let play(n)=numbering("1",n)
  let folio(l)={let b=query(<ybu-body>).at(0,default:none);if b==none or l.page() < b.location().page(){""}else{play(l.page() - b.location().page() + 1)}}
  show:oni-academic-defaults
  set document(title:meta.title,author:people)
  set text(font:cn,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,spacing:10pt,leading:10pt)
  page(..sheet,header:none,footer:none,numbering:none,{
    set text(font:sans,size:14pt,top-edge:14pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,spacing:0pt,leading:5pt,justify:false)
    v(73pt);align(right,block(width:197pt,text(size:10.5pt,[学校代码：10184])))
    v(109pt);centered([延边大学继续教育学院],40pt,w:"regular")
    v(53pt);centered([本科毕业论文],44pt,w:"regular")
    v(47pt)
    align(center,grid(columns:(70pt,300pt),row-gutter:22pt,align:left+top,
      [题　　目：],meta.title,
      [学生姓名：],people.join("、"),
      [学　　号：],if meta.is_blind{""}else{g("student_id")},
      [专　　业：],g("major"),
    ))
    v(104pt)
    centered([#g("year")　年　#g("month")　月],18pt,f:cn,w:"regular")
  })
  set page(..sheet,header:none,numbering:none,footer:context {
    let v=folio(here());if v!=""{centered(v,10.5pt,f:latin-serif,w:"regular")}
  })
  let body-mark()=[#metadata(none)<ybu-body>]
  let chapter(..xs)={let a=xs.pos();if a.len()==1{[第#numbering("一",a.first())章]}else{numbering("1.1",..a)}}
  let app(..xs)={let a=xs.pos();if a.len()==1{[附录 #numbering("A",a.first())]}else{numbering("A.1",..a)}}
  set heading(numbering:chapter)
  show heading:it=>{
    let lv=it.level
    let plain=it.numbering==none
    let n=(18pt,15pt,14pt,12pt).at(lv - 1,default:12pt)
    let title=if plain{it.body}else{context [#counter(heading).display(it.numbering)#h(.65em)#it.body]}
    let special=plain and it.body==[引　　言]
    if lv==1{next()}
    block(width:100%,sticky:true,above:if lv==1{0pt}else{9pt},below:if lv==1{22pt}else{4pt},{
      [#metadata(it.location())<ybu-destination>]
      context if special or (lv==1 and not plain and counter(heading).at(it.location()).at(0,default:0)==1){body-mark()}
      if lv==1{centered(title,n)}else{
        set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
        text(title,font:sans,size:n,weight:"bold")
      }
    })
  }
  show outline.entry:it=>context{
    let l=it.element.location()
    let a=query(<ybu-destination>).find(x=>x.value==l)
    let dest=if a==none{l}else{a.location()}
    set text(font:if it.level==1{sans}else{cn},size:12pt)
    set par(first-line-indent:0pt,spacing:10pt,leading:10pt,justify:false)
    let p=it.prefix()
    link(dest,block(width:100%,inset:(left:(it.level - 1)*1em),[
      #if p!=none{[#p#h(.6em)]}#it.body()#h(.35em)#box(width:1fr,repeat[.])#h(.35em)#folio(dest)
    ]))
  }
  let abstract(c,keys,en:false)={
    centered(if en{[Abstract]}else{[摘　　要]},if en{12pt}else{18pt},f:if en{latin-serif}else{sans})
    v(22pt)
    set text(font:if en{latin-serif}else{cn},size:12pt)
    c
    if keys.len()>0{
      v(9pt)
      text(weight:"bold",if en{[Keywords: ]}else{[关键词：]})+keys.join(if en{"; "}else{"；"})
    }
    next()
  }
  if has("abstract"){abstract(slots.abstract,meta.keywords_list)}
  if has("abstract-en"){abstract(slots.at("abstract-en"),meta.keywords_en_list,en:true)}
  centered([目　　录],18pt);v(22pt)
  outline(title:none,depth:3)
  if g("lists")==true{
    next()
    show outline.entry:it=>context{
      set par(first-line-indent:0pt,spacing:10pt)
      link(it.element.location(),[#it.prefix()#h(.6em)#it.body()#box(width:1fr,repeat[.])#folio(it.element.location())])
    }
    centered([图清单],18pt);outline(target:figure.where(kind:image),title:none)
    v(22pt);centered([表清单],18pt);outline(target:figure.where(kind:table),title:none)
  }
  if has("symbols"){next();centered([符号说明],18pt);v(22pt);slots.symbols}
  let c=counter("ybu-endnote")
  set footnote.entry(separator:[],gap:0pt,clearance:0pt)
  show footnote.entry: _=>[]
  show footnote:n=>{
    c.step()
    context {
      let i=c.get().first()
      [#metadata((i,n.body))<ybu-endnote>]
      link(label("ybu-note-"+str(i)),super(str(i)))
    }
  }
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let appmode=state("ybu-appendix",false)
  let formula(n)={
    let v=counter(heading).get().at(0,default:0)
    if appmode.get(){[(#numbering("A",calc.max(1,v))#n)]}
    else{[(#calc.max(1,v)-#n)]}
  }
  let seq(n)={
    let v=counter(heading).get().at(0,default:0)
    if appmode.get(){[#numbering("A",calc.max(1,v))#n]}
    else{[#calc.max(1,v)-#n]}
  }
  set figure(numbering:seq)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:it=>block(sticky:it.kind == table,width:100%,align(center,it.supplement+it.counter.display(seq)+h(1em)+it.body))
  set math.equation(numbering:formula,supplement:[式])
  let parts(c)=if c.func()==[].func(){c.children}else{(c,)}
  let captioned(x)=x.func()==heading and x.depth==1
  let plaintext(c)={
    if c==none{""}
    else if c.func()==text{if c.text==none{""}else{c.text}}
    else if c.func()==[].func(){c.children.map(plaintext).join("")}
    else{""}
  }
  let main=parts(slots.body)
  let in-main=main.position(x=>captioned(x) and plaintext(x.body).replace(regex("\s"),"")=="引言")
  let first=main.position(captioned)
  let has-leading=first==none
  if has("introduction"){let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if intro-titled{for item in intro-nodes{
        if item.func()==heading and item.depth==1{{set heading(numbering:none);item}}else{item}
      }}else{heading([引　　言],numbering:none);intro-content}}
  else if in-main!=none{none}
  else if has-leading{heading([引　　言],numbering:none)}
  else{none}
  for x in main{
    if captioned(x){
      let r=plaintext(x.body)
      let t=if r==none{""}else{r.replace(regex("\s"),"")}
      if t=="引言"{tagged-h(x,heading([引　　言],numbering:none))}
      else if t=="结论"{tagged-h(x,heading([结　　论],numbering:none))}
      else{reset();x}
    }else{x}
  }
  if has("conclusion"){heading([结　　论],numbering:none);slots.conclusion}
  context if query(<ybu-endnote>).len()>0{
    heading([注　　释],numbering:none)
    for q in query(<ybu-endnote>){
      let (i,t)=q.value
      [#metadata(i)#label("ybu-note-"+str(i))]
      block({set par(first-line-indent:0pt); [#box(super(str(i)))#h(.5em)#t]})
    }
  }
  if has("bibliography") and slots.bibliography!=none and slots.bibliography!=[]{heading([参考文献],numbering:none);render-bib(slots.bibliography)}
  if has("appendix"){
    appmode.update(true)
    counter(heading).update(0)
    set heading(numbering:app)
    show heading.where(level:1):it=>{reset();it}
    let a=parts(slots.appendix);let k=a.position(captioned)
    if k==none{heading([附录],numbering:none)}else{
      let last=a.slice(0,k).enumerate().filter(((_,x))=>x not in ([],[ ]) and x.func()!=parbreak).map(x=>x.first()).last(default:none)
      let at=if last!=none and a.at(last).func()==(context []).func(){last}else{k}
      a=a.slice(at,k)+(a.at(k),)+a.slice(0,at)+a.slice(k+1)
    }
    a.join()
    appmode.update(false)
  }
  if has("acknowledgements") and not meta.is_blind{heading([谢　　辞],numbering:none);slots.acknowledgements}
}
