#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  set footnote.entry(separator: none, clearance: 0pt, gap: 0pt)
  show footnote.entry: none
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let humanities=g("humanities")==true
  let by-chapter=g("chapter_objects")==true
  let ttl=[#meta.title#if g("subtitle")!=""{linebreak();[——#g("subtitle")]}]
  let et=[#g("title_en")#if g("subtitle_en")!=""{[: #g("subtitle_en")]}]
  let p(k)=if blind{""}else{g(k)}
  let ns=if blind{()}else{meta.authors.map(x=>x.name)}
  let face=latin-serif+zh-serif
  let sans=zh-sans
  let paper=(paper:"a4",margin:(top:25mm,bottom:25mm,left:25mm,right:20mm))
  let leaf(c)=page(..paper,header:none,footer:none,numbering:none,c)
  let cen(c,n:16pt,f:sans,w:"bold")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:0pt)
    text([#c],size:n,font:f,weight:w)
  })
  let new()=pagebreak(weak:true)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.depth==1
  let sec(..x)={
    let a=x.pos();let i=a.last()
    if not humanities{numbering("1.1",..a)}
    else if a.len()==1{[#numbering("一",i)、]}
    else if a.len()==2{[（#numbering("一",i)）]}
    else if a.len()==3{[#i、]}
    else if a.len()==4{[（#i）]}
    else{"①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters().at(i - 1,default:str(i))}

  }
  show:oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  if g("omit_inner_cover")!=true{leaf({
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    cen([安徽大学],n:36pt,f:face);v(8pt)
    cen([本科毕业论文（设计、创作）],n:27pt,f:face)
    v(4pt);cen([（内封）],n:18pt,f:face)
    v(1fr)
    let val(c)=block(width:100%,inset:(top:4pt,bottom:4pt,x:3pt),stroke:(bottom:.5pt),text([#c],font:face,size:14pt))
    let key(c)=text(c,font:face,weight:"bold",size:14pt)
    let checks(xs,selected)=xs.map(x=>if x==selected{[☑#x]}else{[□#x]}).join(h(4pt))
    grid(columns:(30mm,1fr),align:left+horizon,row-gutter:9pt,
      key("题　　目："),val(ttl),
      key("题目类别："),text(checks(("论文","设计","创作","调查报告","其他"),g("topic_type")),size:13pt))
    v(9pt)
    let rows=(("学生姓名：",ns.join("、"),"学　　号：",p("student_id")),
      ("所在院系：",p("college"),"专　　业：",g("major")),
      ("入学时间：",p("entry_date"),"培养类型：",checks(("主修","辅修"),g("study_type"))),
      ("导师姓名：",p("advisor"),"所在单位：",p("advisor_org")),
      ("校外导师：",p("external_advisor"),"所在单位：",p("external_org")))
    grid(columns:(30mm,1fr,30mm,1fr),align:left+horizon,row-gutter:9pt,
      ..rows.map(((kl,vl,kr,vr))=>(key(kl),val(vl),key(kr),val(vr))).flatten())
    v(9pt);grid(columns:(30mm,1fr),align:left+horizon,key("完成时间："),val(p("finish_date")))
    v(.75fr);cen([安徽大学教务处　制],n:16pt,f:face)
  })}
  let chaptered=nodes(slots.body).any(root)
  set page(..paper,header:none,footer:none,numbering:none)
  set heading(numbering:sec)
  show heading:it=>{
    let i=it.level
    let app=it.numbering==none
    let bib=it.body==[主要参考文献（含注释）]
    let appendix=it.supplement==[附录]
    let decor=bib or appendix or it.body==[致　谢]
    set text(font:if (humanities and i==1) or decor{sans}else{face},size:if decor{14pt}else{12pt},weight:if i==1 or (humanities and i==2){"bold"}else{"regular"})
    set par(first-line-indent:0pt,spacing:0pt,leading:8pt,justify:false)
    align(if bib or appendix{left}else if (humanities and i==1) or app{center}else{left},block(sticky:true,above:6pt,below:4pt,
      inset:(left:if bib or (humanities and i>1){2em}else{0pt}),it))
  }
  let section(t,c,break-page:true)={if break-page{new()};heading(t,numbering:none);c}
  let kw(t,x,sep,f:face)=if x.len()>0{
    v(11pt);block(inset:(left:2em),{
      set par(first-line-indent:0pt)
      text([#t#x.join(sep)],font:f,size:12pt,weight:"bold")
    })
  }
  let first=true
  let nt=counter("sufe-endnote")

  show footnote:n=>{
    nt.step()
    context{
      let i=nt.get().first()
      [#metadata((i,n.body))<sufe-endnote>]
      link(label("sufe-endnote-"+str(i)),super([#i]))
    }
  }
  if "abstract" in slots{
    v(16pt);align(center,block(width:100%,inset:(x:2em),cen(ttl)));v(16pt);cen([摘　要],n:14pt);v(5pt)
    {set text(font:zh-fangsong,size:10.5pt);set par(leading:5.5pt,spacing:5.5pt);slots.abstract}
    kw([关键词：],meta.keywords_list,"；")
    first=false
  }
  if "abstract-en" in slots{
    if not first{new()}
    v(16pt);if g("title_en")!=""{align(center,block(width:100%,inset:(x:2em),cen(et,n:14pt,f:latin-serif)));v(16pt)}
    cen([Abstract],n:14pt,f:latin-serif);v(5pt)
    {set text(font:latin-serif,size:10.5pt,lang:"en");set par(leading:5.5pt,spacing:5.5pt);slots.at("abstract-en")}
    kw([Keywords: ],meta.keywords_en_list.map(lower),"; ",f:latin-serif)
    first=false
  }
  if chaptered{
    if not first{new()}
    cen([目　录],n:14pt);v(14pt)
    {set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    set text(font:face,size:12pt,weight:"bold");outline(title:none,depth:3,indent:if humanities{2em}else{1em})}
    first=false
  }
  if not first{new()}
  set page(..paper,header:none,footer:context cen(counter(page).display("1"),n:10.5pt,f:face,w:"regular"),footer-descent:4mm,numbering:"1")
  counter(page).update(1);counter(heading).update(0)
  set figure.caption(separator:[：])
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(above:0pt,below:0pt,inset:(bottom:6pt),cen([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],n:10.5pt,f:face,w:"regular"))
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1pt),..h.children.map(x=>strong(x)),
          table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:5pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  set math.equation(supplement:[式],numbering:"（1）",number-align:right)
  show math.equation:set par(leading:0pt)
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none{
      link(e.location(),[式#numbering(e.numbering,..counter(math.equation).at(e.location()))])
    }else{r}
  }
  let notes=context {
    let items=query(<sufe-endnote>)
    if items.len()>0{
      v(8pt);align(left,text([注释],font:sans,size:12pt,weight:"bold"))
      for q in items{
        let (i,b)=q.value
        [#metadata(i)#label("sufe-endnote-"+str(i))]
        block({set par(first-line-indent:0pt);link(q.location(),[#i.]);h(1em);b})
      }
    }
  }
  let series(xs,ap:false)={
    let j=0
    if ap and not xs.any(root){new();heading([附录 A],numbering:none,supplement:[附录]);j=1}
    let first=if ap{xs.position(root)}else{none}
    for (idx,x) in xs.enumerate(){
      if first!=none and idx < first{continue}
      if root(x){
        new();j+=1
        if by-chapter or ap{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
        }
        if ap{
          let prefix=if idx==first{xs.slice(0,idx)}else{()}
          if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
          let h=heading([附录 #numbering("A",j)],numbering:none,supplement:[附录])
          let a=x.at("label",default:none)
          if a==none{h}else{[#h#a]}
          cen(x.body,n:14pt)
          {set figure(numbering:i=>numbering("A-1",j,i));set math.equation(numbering:i=>[（#numbering("A.1",j,i)）]);prefix.join()}
        }else{x}
      }else{
        let k=calc.max(j,1)
        if ap or by-chapter{
          set figure(numbering:i=>numbering(if ap{"A-1"}else{"1.1"},k,i))
          set math.equation(numbering:i=>[（#numbering(if ap{"A.1"}else{"1.1"},k,i)）])
          x
        }else{x}
      }
    }
  }
  series(nodes(slots.body))
  if "conclusion" in slots{section([结论],slots.conclusion)}
  let bib=slots.bibliography
  context if (bib!=none and bib!=[]) or query(<sufe-endnote>).len()>0{
    new();heading([主要参考文献（含注释）],numbering:none)
    pad(left:2em,{
      set text(font:zh-fangsong,size:10.5pt)
      if bib!=none and bib!=[]{render-bib(bib,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt)}
      notes
    })
  }
  if "appendix" in slots{new();series(nodes(slots.appendix),ap:true)}
  if not blind and "acknowledgements" in slots{section([致　谢],slots.acknowledgements)}
}
