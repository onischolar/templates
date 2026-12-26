#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:35mm,bottom:26mm,x:27mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let anonymous=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if anonymous{""}else{g(k)}
  let names=if anonymous{()}else{meta.authors.map(x=>x.name)}
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.depth==1
  let chapter(..xs)={
    let a=xs.pos()
    if a.len()<=2{[第#numbering("1.1",..a)#(if a.len()==1{"章"}else{"节"})]}
    else if a.len()==3{numbering("1.1.1",..a)}
    else if a.len()==4{numbering("（1）",a.last())}
    else{numbering("①",a.last())}
  }
  let cen(c,n:12pt,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    text([#c],size:n,font:f,weight:w)
  })
  let leaf(c,m:margin)=page(paper:"a4",margin:m,header:none,footer:none,numbering:none,c)
  let new()=pagebreak(weak:true)
  let title(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(size:12pt,font:face,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:10pt,spacing:10pt,justify:true)
  leaf({
    align(right,block({set par(first-line-indent:0pt);text([班　级：#p("class_name") #linebreak() 学　号：#p("student_id")],size:10.5pt)}))
    v(12mm);align(center,grid(columns:(23.5mm,auto),column-gutter:10pt,align:center+horizon,image("cover-badge.png",width:23.5mm),cen([北京化工大学],n:35pt,f:zh-kai)))
    v(12pt);cen([毕业设计（论文）],n:35pt,w:"bold")
    v(14pt);line(length:100%,stroke:1.2pt);v(2pt);line(length:100%,stroke:1.2pt)
    v(1fr)
    let rows=(("题　目",meta.title),("专　业",p("major")),("学生姓名",names.join("、")),("指导教师",p("advisor")))
    align(center,block(width:144mm,grid(columns:(31mm,1fr),row-gutter:12pt,align:left+horizon,
      ..rows.map(((k,b))=>(text(k,size:18pt,weight:"bold"),block(width:100%,stroke:(bottom:1pt),inset:(bottom:5pt),cen(b,n:16pt,w:"bold")))).flatten())))
    v(1.3fr);cen(g("date"),n:14pt)
  },m:(top:21mm,bottom:22mm,x:20mm))
  if not anonymous{
    if g("declaration_pdf")!=""{oni-embed-pdf-pages(g("declaration_pdf"),pages:(1,))}
    else if "declaration" in slots{
      leaf({cen([诚信申明],n:16pt);v(22pt);[本人申明：];parbreak();slots.declaration;v(18pt);align(right,[本人签名：　　　　　　年　　月　　日])})
    }
    if g("task_pdf")!=""{oni-embed-pdf-pages(g("task_pdf"))}
  }
  let byline={
    if not anonymous{
      cen([#names.join("、")　#p("class_name")　#p("student_id")],n:10.5pt)
      if p("advisor")!=""{cen([指导教师：#p("advisor")　#p("advisor_rank")],n:10.5pt)}
    }
  }
  let kw(t,k,sep:"；")=if k.len()>0{v(4pt);block(text([#t#k.join(sep)],font:latin-sans+zh-sans,size:14pt))}
  if "abstract" in slots or "abstract-en" in slots{
    leaf({
      if "abstract" in slots{
        cen(upper(meta.title),n:16pt)
        if g("subtitle")!=""{cen(g("subtitle"),n:14pt)}
        byline;v(8pt);[摘要：#slots.abstract];kw([关键词：],meta.keywords_list);v(1fr)
      }
      if "abstract-en" in slots{
        cen(upper(g("title_en")),n:16pt,f:latin-serif)
        v(8pt);text([Abstract: #slots.at("abstract-en")],font:latin-serif);kw([Keywords: ],meta.keywords_en_list,sep:"; ");v(1fr)
      }
    })
  }
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:face,weight:"bold",size:if l<=2{15pt}else{12pt})
    set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
    align(if l<=2{center}else{left},block(above:if it.numbering==none{3pt}else{22pt},below:22pt,sticky:true,it))
  }
  let body=nodes(slots.body)
  if body.any(root){
    leaf({
      show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
        #set text(font:if it.level==1{zh-sans}else{face},size:14pt)
        #it.body()#h(.2em)#box(width:1fr,it.fill)#h(.2em)
        #context [（#counter(page).at(it.element.location()).first()）]
      ]))
      heading([目　录],numbering:none,outlined:false);outline(title:none,depth:3,indent:2em)
    })
  }
  set page(..sheet,header:cen([北京化工大学毕业设计（论文）],n:9pt),
    header-ascent:8.2mm,footer:context cen(counter(page).display("1"),n:10.5pt),footer-descent:5.1mm,numbering:none)
  counter(page).update(1)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show figure.caption:set text(font:latin-serif.slice(0, -2) + zh-sans)
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        table(columns:(1fr,)*h.children.len(),
          table.header(table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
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
    let n=0
    let k=if appendix{items.position(root)}else{none}
    let prefix=if k!=none and k>0{items.slice(0,k)}else{()}
    let anchor=prefix.last(default:none)
    let anchored=anchor!=none and anchor.func()==(context {}).func()
    if anchored{anchor}
    for x in (if k!=none{items.slice(k)}else{items}){
      if root(x){
        new();reset();n+=1
        if appendix{
          let h=heading([附录 #numbering("A",n)　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
          if n==1{for q in (if anchored{prefix.slice(0,-1)}else{prefix}){set heading(numbering:(..xs)=>numbering("A.1",..xs.pos()));set figure(numbering:k=>numbering("A1",1,k));set math.equation(numbering:k=>[（#numbering("A1",1,k)）]);q}}
        }else{x}
      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A1"}else{"1-1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>numbering(f,i,k))
        set math.equation(numbering:k=>[（#numbering(f,i,k)）])
        x
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    title([参考文献],render-bib(slots.bibliography,size:12pt,leading:10pt,entry-spacing:0pt))
  }
  if "symbols" in slots{title([符号说明],slots.symbols)}
  if not anonymous and "acknowledgements" in slots{title([致谢],slots.acknowledgements)}
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    if not xs.any(root){title([附录],[]);reset()}
    series(xs,appendix:true)
  }
}
