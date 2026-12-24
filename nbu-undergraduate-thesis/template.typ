#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let mech=g("mechanics_layout")==true
  let p(k)=if blind{""}else{g(k)}
  let ns=if blind{()}else{meta.authors.map(x=>x.name)}
  let face=latin-serif+zh-serif
  let sans=latin-serif.slice(0, -2) + zh-sans
  let paper=(paper:"a4",margin:(top:25mm,bottom:20mm,left:25mm,right:20mm))
  let leaf(c)=page(..paper,header:none,footer:none,numbering:none,c)
  let cen(c,n:16pt,f:sans,w:"bold")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:0pt)
    text([#c],size:n,font:f,weight:w)
  })
  let new()=pagebreak(weak:true)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.depth==1
  let is-front(loc)=not query(<nbu-main>).any(x=>x.location().page()<=loc.page())
  let show-folio(loc)=query(<nbu-abstract>).any(x=>x.location().page()<=loc.page())
  let fmt(loc)=numbering(if is-front(loc){if mech{"I"}else{"i"}}else{"1"},..counter(page).at(loc))
  let papername=[宁波大学#p("college")本科毕业设计（论文）]
  let hdr=context {
    let i=here().page()
    let start(key)=query(key).find(x=>x.location().page()<=i)
    let main=start(<nbu-main>)
    let abs=if mech{none}else{start(<nbu-abstract>)}
    let toc=start(<nbu-toc>)
    let seed=if main!=none{main}else if abs!=none{abs}else{toc}
    let n=if seed==none{1}else{i - seed.location().page() + 1}
    cen(if (calc.rem(n,2)==0)!=mech{papername}else{meta.title},n:10.5pt,f:face,w:"regular")
    v(2pt);line(length:100%,stroke:.4pt)
  }
  let footer=context if mech or show-folio(here()){cen(fmt(here()),n:10.5pt,f:face,w:"regular")}
  let sec(..a)=numbering("1.1",..a.pos())
  show:oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  leaf({
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    if mech{v(10.5mm)};align(center,image(if mech{"mechanics-wordmark.png"}else{"wordmark.png"},width:if mech{117.5mm}else{111mm}));v(11.5mm)
    cen([本科毕业设计（论文）],n:22pt,f:zh-kai);v(8mm)
    cen([题目：#meta.title],n:18pt,f:sans,w:"regular")
    if g("title_en")!=""{v(2.5mm);cen(g("title_en"),n:18pt,f:latin-serif)}
    v(1fr)
    let rows=(("学　　院",p("college")),("专　　业",g("major")),("班　　级",p("student_class")),("学　　号",p("student_id")),("学生姓名",ns.join("、")),("指导教师",p("advisor")),("完成日期",p("finish_date")))
    align(center,block(width:114mm,grid(columns:(22mm,1fr),row-gutter:0pt,align:left+horizon,
      ..rows.map(((k,v))=>(cen(k,n:15pt,f:face,w:"regular"),block(width:100%,height:auto,stroke:(bottom:.4pt),inset:(left:15mm,top:4.5pt,bottom:8.5pt),
        text([#v],font:sans,size:15pt)))).flatten())))
    v(.22fr)
  })
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else if "declaration" in slots{page(..paper,header:align(center,{cen(papername,n:10.5pt,f:face,w:"regular");v(2pt);line(length:100%,stroke:.4pt)}),header-ascent:6mm,footer:none,numbering:none,slots.declaration)}
    else{page(..paper,header:align(center,{cen(papername,n:10.5pt,f:face,w:"regular");v(2pt);line(length:100%,stroke:.4pt)}),header-ascent:6mm,footer:none,numbering:none,{
      set text(size:14pt,font:face)
      set par(first-line-indent:(amount:2em,all:true),leading:21pt,spacing:21pt,justify:true)
      v(15mm);cen([诚　信　承　诺],n:26pt,f:zh-kai);v(13.5mm)
      [我谨在此承诺：本人所写的毕业论文《#meta.title》的主体均系本人独立完成，没有抄袭行为，凡涉及其他作者的观点和材料，均作了注释，若有不实，后果由本人承担并愿接受校方的处分。]
      v(12.5mm);align(right,block(width:82mm,[
        #cen([承诺人（签名）：　　　　　　　　　],n:14pt,f:face)
        #v(4.5mm)
        #cen(if p("pledge_date")==""{[年　　　月　　　日]}else{p("pledge_date")},n:14pt,f:face)
      ]))
    })}
  }
  let chaptered=nodes(slots.body).any(root)
  set page(..paper,header:hdr,header-ascent:6mm,footer:footer,footer-descent:8mm,numbering:none)
  set heading(numbering:sec)
  show heading:it=>{
    let l=it.level
    let s=(18pt,15pt,14pt).at(l - 1,default:14pt)
    set text(font:sans,size:s,weight:"regular")
    set par(first-line-indent:0pt,spacing:0pt,leading:4pt,justify:false)
    align(if l==1{center}else{left},block(sticky:true,above:if l==1{13.5pt}else{if l==2{5pt}else{0pt}},below:if l==1{26pt}else{if l==2{6pt}else{0pt}},it))
  }
  let section(t,c,break-page:true)={if break-page{new()};heading(t,numbering:none);c}
  let kw(t,x,sep,f:face)=if x.len()>0{
    v(12pt)
    par([#text(t,font:f,weight:"bold")#h(1em)#x.join(sep)])
  }
  show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
    #it.body() #box(width:1fr,it.fill) #context fmt(it.element.location())
  ]))
  if chaptered{
    counter(page).update(1);[#metadata(none)<nbu-toc>]
    cen([目　录],n:18pt,w:"regular");v(17pt)
    {set text(font:face,size:10.5pt)
    set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt)
    outline(title:none,depth:3,indent:1em)}
    new()
  }
  let first=true
  if not mech or not chaptered{counter(page).update(1)};[#metadata(none)<nbu-abstract>]
  if "abstract" in slots{
    cen(meta.title,n:18pt,w:"regular");v(10pt)
    heading([摘　要],numbering:none)
    {set text(font:zh-kai,size:12pt);set par(leading:10pt,spacing:10pt);slots.abstract;kw([关键字],meta.keywords_list,"；",f:latin-serif.slice(0, -2) + zh-sans)}
    first=false
  }
  if "abstract-en" in slots{
    if not first{new()}
    if g("title_en")!=""{cen(g("title_en"),n:18pt,f:latin-serif);v(10pt)}
    heading([Abstract],numbering:none)
    {set text(font:latin-serif,size:12pt,lang:"en")
    set par(leading:10pt,spacing:10pt,first-line-indent:(amount:1em,all:true))
    slots.at("abstract-en");kw([KEYWORDS],meta.keywords_en_list,"; ",f:latin-serif)}
    first=false
  }
  if not first{new()}
  counter(page).update(1);counter(heading).update(0);[#metadata(none)<nbu-main>]
  set figure.caption(separator:h(.65em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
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
          block(inset:(bottom:5pt),cen([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],n:10.5pt,f:face,w:"regular"))
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1pt),..h.children.map(x=>strong(x)),
          table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:5pt))
  show table:set text(font:face,size:if g("compact_tables")==true{9pt}else{10.5pt})
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(size:9pt,font:face)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let series(xs,ap:false)={
    let j=0
    if ap and not xs.any(root){heading([附录],numbering:none);j=1;counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    for x in xs{
      if root(x){
        new();j+=1
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        if ap{
          let h=heading([附录 #numbering("A",j)　#x.body],numbering:none)
          let a=x.at("label",default:none)
          if a==none{h}else{[#h#a]}
          counter(heading).update((j,0))
        }else{x}
      }else{
        let k=calc.max(j,1)
        set heading(numbering:if ap{(..z)=>numbering("A.1",..z.pos())}else{sec})
        set figure(numbering:i=>numbering(if ap{"A-1"}else{"1-1"},k,i))
        set math.equation(numbering:i=>[(#numbering(if ap{"A.1"}else{"1.1"},k,i))])
        x
      }
    }
  }
  series(nodes(slots.body))
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],render-bib(slots.bibliography,size:if mech{12pt}else{10.5pt},leading:if mech{6pt}else{5.25pt},entry-spacing:0pt))
  }
  if not blind and "acknowledgements" in slots{section([致　谢],slots.acknowledgements)}
  if "appendix" in slots{
    new()
    let xs=nodes(slots.appendix)
    let first=xs.position(root)
    if first==none{series(xs,ap:true)}
    else{
      let intro=xs.slice(0,first)
      if intro.len()>0 and repr(intro.last().func())=="context"{intro.pop()}
      series((xs.at(first),)+intro+xs.slice(first+1),ap:true)
    }
  }
}
