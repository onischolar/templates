#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:25mm,bottom:25mm,inside:30mm,outside:25mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let g(k)=meta.at(k,default:"")
  let anonymous=meta.is_blind
  let p(k)=if anonymous{""}else{g(k)}
  let ns=if anonymous{()}else{meta.authors.map(a=>a.name)}
  let author=ns.join("、")
  let chapter(..xs)={
    let a=xs.pos()
    if a.len()==1{[第#a.first()章#h(1em)]}else{[#numbering("1.1",..a)#h(1em)]}
  }
  let root(x)=x.func()==heading and {let lv=x.fields().at("level",default:auto);if lv==auto{x.fields().at("depth",default:1)==1}else{lv==1}}
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:4pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let back()=leaf(box(width:0pt,height:0pt))
  let empty-back(loc)=query(<usst-end>).any(x=>x.location().page()==loc.page()-1) and query(<usst-start>).any(x=>x.location().page()==loc.page()+1)
  let running=context if not empty-back(here()){
    let n=counter(page).get().first()
    if calc.odd(n){cen(meta.title,n:9pt)}
    else if not anonymous{cen([上海理工大学本科毕业论文（设计）],n:9pt)}
  }
  let folio(fmt)=context {
    let n=counter(page).get().first()
    if not empty-back(here()){
      align(if calc.odd(n){right}else{left},text(numbering(fmt,n),font:latin-serif,size:9pt))
    }
  }
  let recto()={
    [#metadata(none)<usst-end>]
    pagebreak(weak:true,to:"odd")
    [#metadata(none)<usst-start>]
  }
  show: oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:3pt,justify:true)
  if not anonymous and g("signed_cover_pdf")!=""{oni-embed-pdf-pages(g("signed_cover_pdf"),pages:(1,))}
  else{leaf({
    set par(first-line-indent:0pt,spacing:0pt,leading:5pt,justify:false)
    v(3mm)
    if not anonymous{align(center,image("wordmark.jpeg",width:69.67mm))}else{v(14.54mm)}
    v(39pt);cen([本科毕业论文（设计）],n:33pt,font:zh-kai,w:"bold")
    v(8pt);cen([FINAL PROJECT/THESIS OF UNDERGRADUATE],n:12pt,font:latin-serif,w:"bold")
    v(6pt);cen([(#g("year") 届)],n:16pt,font:zh-kai,w:"bold")
    v(1fr)
    block(width:100%,inset:(x:48pt),{
      cen(meta.title,n:22pt,w:"bold")
      v(12pt);cen(g("title_en"),n:18pt,font:latin-serif,w:"bold")
    })
    v(1fr)
    let fields=(("学　　院",p("department")),("专　　业",p("major")),("学生姓名",author),
      ("学　　号",p("student_id")),("指导教师",p("advisor")),("完成日期",g("date")))
    align(center,block(width:78%,text(size:14pt,weight:"bold",grid(columns:(6em,1fr),
      row-gutter:9pt,align:center+horizon,..fields.map(((k,v))=>(text(k),text(v))).flatten()))))
    v(23pt)
  })}
  back()
  let major-title(c,font:face)=block(above:0pt,below:30pt,sticky:true,cen(c,n:16pt,font:font,w:"bold"))
  let section-title(c,font:face)={v(60pt);major-title(c,font:font)}
  if not anonymous{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      section-title([承诺书])
      [本人郑重承诺：所呈交的毕业论文“#meta.title”是在导师的指导下，严格按照学校和学院的有关规定由本人独立完成。文中所引用的观点和参考资料均已标注并加以注释。论文研究过程中不存在抄袭他人研究成果和伪造相关数据等行为。如若出现任何侵犯他人知识产权等问题，本人愿意承担相关法律责任。]
      v(34pt);align(right,[承诺人(签名)：#"______________________"])
      v(17pt);align(right,[日期：　　　 年　　 月　　 日])
    })}
    back()
  }
  set heading(numbering:chapter,supplement:[章])
  show heading: it=>{
    let l=it.level
    if l==1{
      v(60pt)
      set text(font:face,weight:"bold",size:16pt)
      set par(first-line-indent:0pt,leading:5pt,justify:false)
      align(center,block(above:0pt,below:30pt,sticky:true,it))
    }else{
      set text(font:face,weight:"bold",size:if l==2{14pt}else{12pt})
      set par(first-line-indent:0pt,leading:3pt,justify:false)
      block(above:if l==2{15pt}else{7.5pt},below:if l==2{7.5pt}else{0pt},sticky:true,it)
    }
  }
  let kw(tag,x)=if x.len()>0{
    v(15pt)
    block({set par(first-line-indent:0pt);strong(tag);x.join("  ")})
  }
  let body=nodes(slots.body)
  set page(..sheet,header:none,footer:none,numbering:none)
  if "abstract" in slots{
    [#metadata(none)<usst-cn-abstract>]
    section-title([摘　要]);slots.abstract;kw([关键词：],meta.keywords_list)
    recto()
  }
  if "abstract-en" in slots{
    {
      [#metadata(none)<usst-en-abstract>]
      set text(font:latin-serif,lang:"en")
      section-title([ABSTRACT],font:latin-serif);slots.at("abstract-en");kw([KEY WORDS: ],meta.keywords_en_list)
    }
    recto()
  }
  set page(..sheet,header:none,footer:folio("i"),footer-descent:3.6mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots or "abstract-en" in slots or body.any(root){
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),weight:if it.level==1{"bold"}else{"regular"})#box(width:1fr,it.fill)
      #context numbering("1",..counter(page).at(it.element.location()))
    ]))
    section-title([目　录])
    context for (label,caption) in ((<usst-cn-abstract>,[摘要]),(<usst-en-abstract>,[ABSTRACT])){
      let r=query(label)
      if r.len()>0{block(inset:(left:24pt),above:7.5pt,link(r.first().location(),strong(caption)))}
    }
    block(inset:(left:24pt),outline(title:none,depth:3,indent:1em))
    recto()
  }
  set page(..sheet,header:running,header-ascent:7.2mm,footer:folio("1"),footer-descent:3.6mm,numbering:none)
  counter(page).update(1)
  counter(heading).update(0)
  let title(t,c)={recto();heading(t,numbering:none);c}
  let notes=g("endnotes")==true
  let nc=counter("usst-note")
  set footnote.entry(separator: none, clearance: 0pt, gap: 0pt) if notes
  show footnote.entry: note=>if notes{[]}else{note}
  show footnote: note=>if not notes{note}else{
    nc.step()
    context{
      let n=nc.get().first()
      [#metadata((n,note.body))<usst-note-source>]
      link(label("usst-note-"+str(n)),super(str(n)))
    }
  }
  let endnotes=context{
    let items=query(<usst-note-source>)
    if items.len()>0{title([注释],for q in items{
      let (n,b)=q.value
      [#metadata(n)#label("usst-note-"+str(n))]
      block({set par(first-line-indent:0pt);link(q.location(),str(n));h(1em);b})
    })}
  }
  set enum(full:true,indent:2em,numbering:(..xs)=>{
    let ns=xs.pos()
    let n=ns.last()
    if ns.len()==1{[(#n)]}else if n<=20{"①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters().at(n - 1)}else{[#n)]}
  })
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(above:0pt,below:0pt,inset:(bottom:6pt),cen([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],n:10.5pt,font:face))
        })
        table(columns:(1fr,)*n,
          table.header(repeat,table.hline(stroke:1.5pt),..h.children,table.hline(stroke:1pt)),
          ..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(items,appendix:false)={
    let n=0
    let first=if appendix{items.position(root)}else{none}
    for (idx,x) in items.enumerate(){
      if first!=none and idx < first{continue}
      if root(x){
        if n>0{recto()};reset()
        n+=1
        if appendix{
          let prefix=if idx==first{items.slice(0,idx)}else{()}
          if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
          counter(heading).update(n - 1)
          let h=if x.body==[]{heading([附录 #numbering("A",n)],numbering:none)}else{heading(x.body,numbering:k=>[附录 #numbering("A",k)],supplement:[节])}
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
          {set heading(numbering:(..xs)=>numbering("A.1",..xs.pos()));set figure(numbering:k=>numbering("A.1",n,k));set math.equation(numbering:k=>[（#numbering("A.1",n,k)）]);prefix.join()}
        }else{x}

      }else{
        let i=calc.max(1,n)
        set heading(numbering:if n==0{none}else if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>if n==0{numbering("1",k)}else{numbering(if appendix{"A.1"}else{"1.1"},i,k)})
        show figure.where(kind:image):set figure(supplement:if appendix{[图]}else{[图]})
        show figure.where(kind:table):set figure(supplement:if appendix{[表]}else{[表]})
        set math.equation(numbering:k=>if n==0{[（#k）]}else{[（#numbering(if appendix{"A.1"}else{"1.1"},i,k)）]})
        x
      }
    }
  }

  series(body)
  if notes{endnotes}
  if slots.bibliography!=none and slots.bibliography!=[]{
    title([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:2.6pt,entry-spacing:0pt))
  }
  if not anonymous and "acknowledgements" in slots{title([致　谢],slots.acknowledgements)}
  if "appendix" in slots{
    recto()
    let xs=nodes(slots.appendix)
    series(if xs.any(root){xs}else{(heading([]),)+xs},appendix:true)
  }
}
