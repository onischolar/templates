#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context{
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let b=meta.is_blind
  let names=if b{()}else{meta.authors.map(a=>a.name)}
  let face=zh-serif
  let geo=(paper:"a4",margin:30mm)
  let br()=pagebreak(weak:true)
  let cent(t,n:16pt,f:zh-sans,w:"bold")=align(center,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    text(t,size:n,font:f,weight:w)
  })
  let bare(x)=page(..geo,header:none,footer:none,numbering:none,x)
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:8pt,spacing:8pt)
  if not b and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"))}
  else{bare({
    v(15.6pt);cent([学士学位论文],n:26pt,f:face)
    v(69.45pt);align(center,block(width:82%,cent(meta.title,n:22pt)))
    if not b{
      v(58.11pt)
      set text(size:16pt,weight:"bold")
      set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
      let fields=(("学　　号",g("student_id")),("姓　　名",names.join("、")),("学科专业",g("major")),
        ("指导教师",g("advisor")),("",g("coadvisor")),("培养单位",g("college"))).filter(r=>r.last()!="")
      if fields.len()>0{
        align(center,grid(columns:(7em,290pt),align:left+top,column-gutter:6pt,row-gutter:12pt,
          ..fields.map(((k,v))=>(if k==""{[]}else{[#k：]},v)).flatten()))
      }
      if g("date")!=""{v(22.68pt);cent(g("date"),n:16pt,f:face,w:"regular")}
    }
  })}
  if not b{
    if g("originality_pdf")!=""{oni-embed-pdf-pages(g("originality_pdf"))}
    else{bare({
      cent([中国地质大学（武汉）学士学位论文原创性声明]);v(11.2pt)
      set text(size:14pt)
      set par(leading:10pt,spacing:10pt)
      [本人郑重声明：本人所呈交的学士学位论文《#meta.title》，是本人在指导老师的指导下，在中国地质大学（武汉）攻读学士学位期间独立进行研究工作所取得的成果。论文中除已注明部分外不包含他人已发表或撰写过的研究成果，对论文的完成提供过帮助的有关人员已在文中说明并致以谢意。]
      par[本人所呈交的学士学位论文没有违反学术道德和学术规范，没有侵权行为，并愿意承担由此而产生的法律责任和法律后果。]
      v(30pt);align(right,[学位论文作者签名：#h(5em)  日 期：　　年　　月　　日])
    })}
    if g("ai_declaration_pdf")!=""{oni-embed-pdf-pages(g("ai_declaration_pdf"))}
  }
  set page(..geo,header:none,footer:none,numbering:none)
  let abstract(k,t,kw,en:false)={
    cent(k,n:18pt,f:if en{latin-serif}else{zh-sans});v(20pt);t
    if kw.len()>0{block(above:12pt,{
      set par(first-line-indent:0pt)
      [#strong(if en{[Key Words: ]}else{[关键词：]})#kw.join(if en{"; "}else{"；"})]
    })}
    br()
  }
  if "abstract" in slots{abstract([摘要],slots.abstract,meta.keywords_list)}
  if "abstract-en" in slots{abstract([Abstract],slots.at("abstract-en"),meta.keywords_en_list,en:true)}
  let hnum(..ns)={
    let a=ns.pos()
    if a.len()==1{[第#numbering("一",a.first())章]}else{numbering("1.1",..a)}
  }
  set heading(numbering:hnum)
  let heading-label(x)=if x.numbering==none{x.body}else{
    [#numbering(x.numbering,..counter(heading).at(x.location()))#h(1em)#x.body]
  }
  show heading:x=>context{
    let l=x.level
    let n=if l==1{16pt}else if l==2{14pt}else{12pt}
    let a=if l==1{40pt}else{20pt}
    block(width:100%,above:a,below:a,sticky:true,{
      set par(first-line-indent:0pt,leading:20pt - n,spacing:20pt - n,justify:false)
      align(if l<=2{center}else{left},text(heading-label(x),font:zh-sans,size:n,weight:if l<=2{"bold"}else{"regular"}))
    })
  }
  let fol(loc)=counter(page).at(loc).first()
  let row(k,p,d:0pt,fs:12pt)=block({
    set text(size:fs)
    set par(first-line-indent:0pt,leading:20pt - fs,spacing:20pt - fs,justify:false)
    link(k,[#h(d)#p.at(0)#box(width:1fr,repeat([·],gap:2pt))#p.at(1)])
  })
  cent([目　录]);v(20pt)
  let lists=g("lists")==true
  context{
    let bodypage=query(<cug-body>).first().location().page()
    for x in query(heading).filter(h=>h.outlined and h.level<=3){
      let k=x.location()
      row(k,(heading-label(x),if k.page() < bodypage{numbering("I",fol(k))}else{str(fol(k))}),d:(x.level - 1)*1em,fs:if x.level==1{14pt}else{12pt})
    }
  }
  br()
  if lists{
    set page(..geo,numbering:none,footer:context align(center,text(counter(page).display("I"),size:10.5pt)))
    counter(page).update(1)
    for (label,kind) in (([图清单],image),([表清单],table)){
      context if query(figure.where(kind:kind)).any(x=>x.caption!=none){
        heading(label,numbering:none)
        for x in query(figure.where(kind:kind)).filter(x=>x.caption!=none){
          let k=x.location()
          row(k,([#x.supplement #numbering(x.numbering,..counter(figure.where(kind:kind)).at(k))#h(1em)#x.caption.body],str(fol(k))))
        }
        br()
      }
    }
  }
  let header= context{
    let n=here().page() - query(<cug-body>).first().location().page() + 1
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    cent(if calc.odd(n){[中国地质大学学士学位论文]}else{if b{meta.title}else{[#names.join("、")：#meta.title]}},n:10.5pt,f:face,w:"regular")
    line(length:100%,stroke:.4pt)
  }
  let footer=context align(if calc.odd(counter(page).get().first()){right}else{left},text(counter(page).display("1"),size:10.5pt))
  set page(..geo,header:header,footer:footer,header-ascent:12mm,footer-descent:10mm,numbering:none)
  counter(page).update(1);[#metadata(none)<cug-body>]
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:set align(center)
  set figure.caption(separator:h(1em))
  let body=slots.body
  let ch(x)=x.func()==heading and x.at("depth",default:1)==1 and x.at("outlined",default:true)
  let render(xs)=if xs.len()>0{context{
    let k=counter(heading).get().first()
    let n(i)=if k==0{str(i)}else{numbering("1.1",k,i)}
    show figure.where(kind:image):set figure(supplement:[图],numbering:n)
    show figure.where(kind:table):set figure(supplement:[表],numbering:n)
    set math.equation(supplement:[式],numbering:i=>[(#n(i))],number-align:right)
    xs.join()
  }}
  let xs=()
  for x in body.at("children",default:(body,)){
    if ch(x){
      render(xs);xs=();context if counter(heading).get().first()>0{br()}
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      x
    }else{xs.push(x)}
  }
  render(xs)
  let sec(name,x)={br();heading(name,numbering:none);x}
  if not b and "acknowledgements" in slots{sec([致谢],slots.acknowledgements)}
  if slots.at("bibliography",default:none) not in (none,[]){sec([参考文献],render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:8pt))}
  if "appendix" in slots{
    sec([附录],{
      counter(heading).update(0)
      set heading(numbering:"A.1")
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
      show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
      set math.equation(supplement:[式],numbering:"(1)",number-align:right)
      slots.appendix
    })
  }
}
