#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let authors=if blind{()}else{meta.authors.map(x=>x.name)}
  let face=zh-serif
  let cn=zh-sans
  let kai=zh-kai
  let en=latin-serif
  let sheet=(paper:"a4",margin:(left:25mm,right:20mm,top:25mm,bottom:20mm))
  let book=(paper:"a4",margin:(left:31.7mm,right:31.7mm,top:25.4mm,bottom:25.4mm))
  let decl=(paper:"a4",margin:(left:25mm,right:25mm,top:25.4mm,bottom:25.4mm))
  let cen(c,n:16pt,w:"bold",f:cn)=align(center,block({
    set par(first-line-indent:0pt,leading:7pt,justify:false);text(c,font:f,size:n,weight:w)
  }))
  let leaf(s,c,head:none,back:none)=page(..s,header:head,background:back,footer:none,numbering:none,{set par(spacing:0pt);c})
  let bar(w)=box(width:w,line(length:100%,stroke:.5pt))
  let asset(k)=if p(k)!=""{oni-embed-pdf-pages(p(k),pages:(1,))}
  let new()=pagebreak(weak:true)
  let line-field(c, min:16pt)=block(width:100%,height:auto,inset:(bottom:1.2pt),stroke:(bottom:.5pt),align(center,{
    set par(first-line-indent:0pt,leading:4pt,justify:false);box(height:min);c
  }))
  let h1(x)=x.func()==heading and x.depth==1
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let xs=nodes(slots.body)
  let folio(k)=context cen(counter(page).display(k),n:9pt,f:en,w:"regular")
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  let heading-no(..n)={let z=n.pos();if z.len()==1{numbering("1.",..z)}else{numbering("1.1",..z)}}
  set heading(numbering:heading-no)
  show heading:h=>{
    let s=h.level
    set par(first-line-indent:0pt,leading:if s==1{8pt}else{6pt},justify:false)
    let z=text(h,font:cn,size:if h.body==[参考文献]{12pt}else{(16pt,15pt,14pt,12pt).at(s - 1,default:12pt)},weight:"bold")
    let centered=s==1 and (h.numbering!=none or h.body!=[参考文献])
    align(if centered{center}else{left},block(sticky:true,above:6pt,below:6pt,z))
  }
  let part(t,c)=if c!=[]{new();heading(t,numbering:none);c}
  let rows=(("学　　院：",p("college")),("系　　别：",p("department")),("专业年级：",p("major")),
    ("学生姓名：",authors.join("、")),("学　　号：",p("student_id")),("指导老师：",p("advisor")))
  if p("cover_pdf")!=""{asset("cover_pdf")}
  else{leaf(book,{
    align(left,image("school-mark.png",width:55.1mm,height:17.3mm,fit:"contain"))
    v(14pt);cen([毕业论文（设计）],n:26pt,f:face);v(34pt)
    set text(size:16pt)
    let cover-title=meta.title
    let title-parts=cover-title.clusters()
    let split=if title-parts.len()>14{let m=calc.min(14,calc.ceil(title-parts.len()/2));(title-parts.slice(0,m).join(),title-parts.slice(m).join())}
      else{(cover-title,"")}
    align(center,block(width:114mm,grid(columns:(31mm,1fr),row-gutter:7pt,align:left+horizon,
      [题　　目：],line-field(strong(split.first())),[],line-field(strong(split.last())),
      ..rows.map(((a,b))=>(a,line-field(b))).flatten())))
    v(16pt);cen([完成时间：#p("date")],n:16pt,w:"regular",f:face)
  })}
  if not blind{
    if p("authorization_pdf")!=""{asset("authorization_pdf")}
    else if g("authorization")==true{leaf(book,{
      cen([毕业论文（设计）使用授权声明],n:22pt,w:"regular",f:face);v(12pt)
      set text(size:14pt);set par(leading:9pt)
      [本人授权汕头大学保存本毕业论文（设计）的电子和纸质文档，允许毕业论文（设计）被查阅和借阅；学校可将本毕业论文（设计）的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或其它复制手段保存和汇编本毕业论文（设计）。]
      v(35pt)
      grid(columns:(1fr,1fr),column-gutter:22pt,row-gutter:16pt,
        [本人签名：#bar(60pt)],[作者签名：#bar(60pt)],
        [日期：#bar(34pt)年#bar(20pt)月#bar(20pt)日],[日期：#bar(34pt)年#bar(20pt)月#bar(20pt)日])
    })}
    if p("declaration_pdf")!=""{asset("declaration_pdf")}
    else{
      let head=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:1pt),{
        set text(font:face,size:9pt)
        [#h(1fr)STU-TA-QR-301-5-V1.0]
      })
      leaf(decl,head:head,back:align(center+horizon,image("commitment-watermark.png",width:165mm)),{
        cen([汕头大学本科生毕业论文（设计）诚信承诺书],n:18pt)
        v(12pt);set text(font:kai,size:15pt);set par(leading:15pt)
        [本人承诺呈交的毕业论文（设计）]
        v(10pt);cen([《#meta.title》],n:15pt,w:"regular",f:kai);v(10pt)
        [是在指导教师的指导下，独立开展研究取得的成果，文中引用他人的观点和材料，均在文后按顺序列出其参考文献，论文（设计）使用的数据真实可靠。]
        v(76pt);align(right,[本人签名：#bar(106pt)]);v(15pt)
        align(right,[日期：#bar(34pt)年#bar(20pt)月#bar(20pt)日])
      })
    }
  }
  set page(..sheet,header:none,footer:folio("I"),footer-descent:6mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{
    cen(meta.title,n:22pt);v(16pt);cen([摘　要],n:18pt);v(12pt)
    slots.abstract
    if meta.keywords_list.len()>0{v(12pt);text(font:cn,[关键词：]);[#meta.keywords_list.join("；")]}
    new()
  }
  if "abstract-en" in slots{
    {set text(font:en,lang:"en")
    if g("title_en")!=""{cen(g("title_en"),n:22pt,f:en);v(16pt)}
    cen([Abstract],n:18pt,f:en);v(12pt)
    slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{v(12pt);[*Keywords*: #meta.keywords_en_list.join("; ")]}}
    new()
  }
  if xs.any(h1){
    cen([目　录]);v(12pt)
    show outline.entry:it=>{
      let x=it.element.location()
      link(x,it.indented(it.prefix(),[
        #set text(size:12pt)
        #it.body()#h(.25em)#box(width:1fr,it.fill)#h(.25em)
        #context [(#numbering("1",..counter(page).at(x)))]
      ]))
    }
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    outline(title:none,depth:3,indent:0pt)
  }
  new()
  set page(..sheet,header:none,footer:folio("1"),footer-descent:6mm,numbering:none)
  counter(page).update(1)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(size:9pt,font:face)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:image):it=>align(center,block(width:86%,it))
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:4pt))
  show table:set text(font:face,size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let c=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.caption!=none and f.numbering!=none{block(width:100%,inset:(bottom:5pt),{
          cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location())) #f.caption.body（续）],n:9pt,w:"regular")
        })})
        table(columns:(1fr,)*n,table.header(c,table.hline(stroke:1.5pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    };f
  }
  set math.equation(supplement:[式],number-align:right)
  let chap=counter(heading)
  set figure(numbering:n=>{
    let here-ch=chap.get().at(0,default:1)
    str(here-ch)+"-"+str(n)
  })
  set math.equation(numbering:"(1)")
  for item in xs{
    if h1(item){
      new()
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
    }
    item
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    new()
    heading([参考文献],numbering:none)
    render-bib(slots.bibliography,size:9pt,leading:6pt,entry-spacing:0pt)
  }
  if "appendix" in slots{
    let extra=nodes(slots.appendix)
    let k=extra.position(h1)
    if k!=none{
      let last=extra.slice(0,k).enumerate().filter(((_,x))=>x not in ([],[ ]) and x.func()!=parbreak).map(x=>x.first()).last(default:none)
      let at=if last!=none and extra.at(last).func()==(context []).func(){last}else{k}
      extra=extra.slice(at,k)+(extra.at(k),)+extra.slice(0,at)+extra.slice(k+1)
      let ix=0
      for e in extra{
        if h1(e){
          new();ix+=1
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          let a=heading([附录 #numbering("A",ix)#h(.5em)#text(size:0pt)[ ]#e.body],numbering:none)
          let tag=e.at("label",default:none)
          if tag==none{a}else{[#a#tag]}
          counter(heading).update((ix,0))
        }else{
          let i=calc.max(1,ix)
          set heading(numbering:(..n)=>numbering("A.1",..n.pos()))
          set figure(numbering:n=>numbering("A",i)+"-"+str(n))
          e
        }
      }
    }else{part([附录],{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);set figure(numbering:n=>"A-"+str(n));set heading(numbering:"A.1");slots.appendix})}
  }
  if not blind{part([致　谢],slots.at("acknowledgements",default:[]))}
  if p("back_cover_pdf")!=""{new();asset("back_cover_pdf")}
  else if not blind and g("blank_back")==true{leaf(book,[])}
}
