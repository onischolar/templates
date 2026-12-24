#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:30mm,bottom:20mm,left:30mm,right:20mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let g(k)=meta.at(k,default:"")
  let anonymous=meta.is_blind
  let p(k)=if anonymous{""}else{g(k)}
  let ns=if anonymous{()}else{meta.authors.map(a=>a.name)}
  let author=ns.join("、")
  let chapter(..xs)={
    let a=xs.pos();let l=a.len()
    if l<=3{[#numbering("1.1",..a)#h(1em)]}
    else if l==4{[#numbering("A",a.last()).#h(1em)]}
    else{[#numbering("a",a.last()).#h(1em)]}
  }
  let root(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:5pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c,background:white)=page(..sheet,header:none,footer:none,numbering:none,fill:background,c)
  let track=if anonymous{[本科毕业设计（论文）]}else{[中国石油大学（北京）本科毕业设计（论文）]}
  let running(t)=move(dy:3mm,stack(dir:ttb,spacing:2pt,cen(t,n:10.5pt),line(length:100%,stroke:.5pt)))
  let on-body(loc)={
    let start=query(<cup-body>).at(0,default:none)
    start!=none and loc.page()>=start.location().page()
  }
  let fmt(loc)=if on-body(loc){"1"}else{"I"}
  let folio=context cen(counter(page).display(fmt(here())),n:10.5pt,font:latin-serif)
  show: oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:0pt,justify:true)
  let form=if g("design")==true{"毕业设计"}else{"毕业论文"}
  let fs=zh-fangsong
  let keys=(("题目",meta.title),("学院名称",p("department")),("专业名称",p("major")),
      ("学生姓名",author),("指导教师",p("advisor")))
  leaf({
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    if not anonymous{
      grid(columns:(1fr,auto),[],[单位代码：11414],[],[学　　号：#p("student_id")])
      v(22mm);align(center,image("cup-wordmark.jpg",width:105mm))
    }else{v(47mm)}
    v(15mm);cen([本科生#form],n:29pt,font:zh-sans,w:"bold")
    v(1fr)
    align(center,grid(columns:(6em,1fr),row-gutter:11pt,column-gutter:10pt,align:left+horizon,
      ..keys.map(((k,v))=>(text(k,font:fs,size:16pt,weight:"bold"),
        block(width:100%,inset:(bottom:4pt),stroke:(bottom:.6pt),text([#v],font:fs,size:16pt,weight:"bold")))).flatten()))
    v(1fr);cen([起止时间：#g("started") 至 #g("date")],n:15pt,w:"bold")
  },background:rgb("#f6ead0"))
  if not anonymous and g("print_spine")==true{
    leaf(align(center+horizon,{
      let parts=(meta.title,author,"中国石油大学（北京）"+g("department"))
      let n=parts.map(x=>x.clusters().len()).sum()
      let fs=calc.min(14pt,610pt/calc.max(1,n))
      let flow(t)=stack(dir:ttb,spacing:0pt,..t.clusters().map(x=>box(height:fs,text(x,font:zh-kai+latin-serif,size:fs,top-edge:1em,bottom-edge:0pt))))
      block(breakable:false,stack(dir:ttb,spacing:8mm,..parts.map(flow)))
    }))
  }
  if not anonymous{
    for k in ("task_pdf","review_pdf"){
      if g(k)!=""{oni-embed-pdf-pages(g(k),pages:(1,))}
    }
  }
  set heading(numbering:chapter,supplement:[章])
  show heading: it=>{
    let l=it.level
    set text(font:zh-sans,weight:"bold",size:(15pt,14pt,12pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(inset:(left:if l>=4{2em}else{0pt}),above:if l==1{18.4pt}else{11.5pt},below:11.5pt,sticky:true,it))
  }
  let header=context {
    let h=query(heading.where(level:1).before(here())).at(-1,default:none)
    let here-title=query(heading.where(level:1)).filter(x=>x.location().page()==here().page()).at(0,default:h)
    let title=if here-title==none{[]}else if here-title.numbering==none{here-title.body}else{
      [#numbering(here-title.numbering,..counter(heading).at(here-title.location()))　#here-title.body]
    }
    running(if not on-body(here()) or title in ([参考文献],[致　谢]) or title==[] or here-title.numbering==none and here-title.body!=[前　言]{track}else{here-title.body})
  }
  let recto()=pagebreak(weak:true)
  let title(t,c,listed:true)={
    recto();heading(t,numbering:none,outlined:listed);c
  }
  let kw(tag,x,sep)=if x.len()>0{
    v(5mm)
    block({set par(first-line-indent:0pt);strong(tag);x.join(sep)})
  }
  set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:3pt,justify:true)
  let body=nodes(slots.body)
  set page(..sheet,header:header,header-ascent:15mm,footer:folio,footer-descent:5.5mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots or "abstract-en" in slots or body.any(root){
    if "abstract" in slots{recto();cen(meta.title,n:15pt,font:zh-sans);v(10pt);heading([摘　要],numbering:none);slots.abstract;kw([关键词：],meta.keywords_list,"；")}
    if "abstract-en" in slots{
      show heading:set text(font:latin-serif)
      set text(font:latin-serif,lang:"en")
      recto();if g("title_en")!=""{cen(g("title_en"),n:15pt,font:latin-serif);v(10pt)};heading([ABSTRACT],numbering:none);slots.at("abstract-en");kw([Key Words: ],meta.keywords_en_list,"; ")
    }
    if body.any(root){
      show outline.entry:it=>link(it.element.location(),it.indented(if it.level==1 and it.element.numbering!=none{[第#counter(heading).at(it.element.location()).first()章]}else{it.prefix()},[
        #text(it.body(),weight:if it.level==1{"bold"}else{"regular"})#h(.3em)#box(width:1fr,it.fill)#h(.3em)#context numbering(fmt(it.element.location()),..counter(page).at(it.element.location()))
      ]))
      title([目　录],outline(title:none,depth:3,indent:2em),listed:false)
    }
  }
  recto()
  counter(page).update(1)
  [#metadata(none)<cup-body>]
  counter(heading).update(0)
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
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{block(width:100%,inset:(bottom:5pt),{
          align(right,text([续表#numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],size:10.5pt))
        })})
        table(columns:(1fr,)*n,
          table.header(repeat,table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.2pt))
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
    let n=0;let sec=0
    for x in items{
      if root(x){
        recto();reset();n+=1;sec=0
        if appendix{
          let h=heading([附录 #numbering("A",n)　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
        }else{x}
      }else if x.func()==heading and x.depth==2 and not appendix{
        sec=if sec==0{1}else{sec + 1};reset();x
      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A1"}else{"1.1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>if appendix{numbering(f,i,k)}else{numbering("1.1.1",i,calc.max(1,sec),k)})
        set math.equation(numbering:k=>if appendix{[(#numbering(f,i,k))]}else{[(#numbering("1.1.1",i,calc.max(1,sec),k))]})
        x
      }
    }
  }
  if "preface" in slots{title([前　言],slots.at("preface"))}
  series(body)
  if not anonymous and "acknowledgements" in slots{title([致　谢],slots.acknowledgements)}
  if slots.bibliography!=none and slots.bibliography!=[]{
    title([参考文献],render-bib(slots.bibliography,size:12pt,leading:11pt,entry-spacing:0pt))
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    let k=xs.position(root)
    if k==none{series((heading(depth:1,[]),)+xs,appendix:true)}
    else{
      let last=xs.slice(0,k).enumerate().filter(((_,x))=>x not in ([],[ ]) and x.func()!=parbreak).map(x=>x.first()).last(default:none)
      let at=if last!=none and xs.at(last).func()==(context []).func(){last}else{k}
      let adjusted=xs.slice(at,k)+(xs.at(k),)+xs.slice(0,at)+xs.slice(k+1)
      series(adjusted,appendix:true)
    }
  }
  if not anonymous and "foreign-original" in slots{title([外文原文],slots.at("foreign-original"),listed:false)}
  if not anonymous and "foreign-translation" in slots{title([外文译文],slots.at("foreign-translation"),listed:false)}
}
