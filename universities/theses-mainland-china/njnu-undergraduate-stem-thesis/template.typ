#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let sw(k)=meta.at(k,default:false)
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let ns=if blind{()}else{meta.authors.map(x=>x.name)}
  let author=ns.join("、")
  let face=latin-serif+zh-serif
  let sans=latin-serif.slice(0, -2) + zh-sans
  let paper=(paper:"a4",margin:1in)
  let leaf(c,fill:none)=page(..paper,header:none,footer:none,numbering:none,fill:fill,c)
  let cen(c,n:16pt,f:sans,w:"bold")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:0pt)
    text([#c],size:n,font:f,weight:w)
  })
  let new()=pagebreak(weak:true)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.depth==1
  let chapter(..p)=if p.pos().len()==1{[第#p.pos().first()章]}else{numbering("1.1",..p.pos())}
  show:oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  leaf({
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    v(4mm);cen([南 京 师 范 大 学],n:24pt,f:face)
    v(14pt);cen([毕 业 论 文（设 计）],n:34pt);v(8pt)
    cen([（#g("cohort") 届）],n:25pt)
    v(1fr);align(center,image("crest.png",width:49mm,height:52mm,fit:"stretch"));v(.8fr)
    let rows=(("题　　目：",meta.title),("学　　院：",p("college")),("专　　业：",g("major")),("姓　　名：",author),("学　　号：",p("student_id")),("指导教师：",p("advisor")))
    align(center,block(width:123mm,grid(columns:(28mm,1fr),row-gutter:9pt,align:left+horizon,
      ..rows.map(((k,v))=>(text(k,font:sans,size:16pt,weight:"bold"),block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),
        cen(v,n:16pt,f:face,w:"regular")))).flatten())))
    v(.7fr);cen([南京师范大学教务处　制],n:14pt,f:face,w:"regular")
  })
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else if "declaration" in slots{leaf(slots.declaration)}
  }
  let roman(loc)=not query(<njnu-body>).any(x=>x.location().page()<=loc.page())
  let fmt(loc)=numbering(if roman(loc){"I"}else{"1"},..counter(page).at(loc))
  let hdr=context{
    let h=query(heading.where(level:1)).filter(x=>x.location().page()<=here().page()).at(-1,default:none)
    if h!=none{
      let t=if h.numbering==none{h.body}else{[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]}
      cen(t,n:10.5pt,f:face,w:"regular")
      v(2pt);line(length:100%,stroke:.5pt)
    }
  }
  let visible=hdr
  let foot=context if not query(heading.where(outlined:false)).any(x=>x.body==[目　录] and x.location().page()==here().page()){cen(fmt(here()),n:10pt,f:face,w:"regular")}
  let front-new()=new()
  set heading(numbering:chapter)
  show heading:it=>{
    let l=it.level
    let s=(16pt,14pt,12pt).at(l - 1,default:12pt)
    set text(font:if it.body==[Abstract]{latin-sans}else{sans},size:s,weight:"bold")
    set par(first-line-indent:0pt,spacing:0pt,leading:4pt,justify:false)
    align(if l==1{center}else{left},block(sticky:true,above:if l==1{12pt}else{6pt},below:if l==1{12pt}else{6pt},it))
  }
  let section(t,c,track:true)={new();heading(t,numbering:none,outlined:track);c}
  let kw(t,x,sep)=if x.len()>0{v(5pt);block({set par(first-line-indent:0pt);strong(t);x.join(sep)})}
  let ap-title(letter,c)=[附录 #letter　#c]
  let chapters=nodes(slots.body)
  set page(..paper,header:visible,header-ascent:5mm,footer:foot,footer-descent:4.2mm,numbering:none)
  counter(page).update(1)
  let first=true
  if "abstract" in slots{heading([摘要],numbering:none);slots.abstract;kw([关键词：],meta.keywords_list,"，");first=false}
  if "abstract-en" in slots{
    if not first{front-new()}
    heading([Abstract],numbering:none)
    text(font:latin-serif,lang:"en",slots.at("abstract-en"));kw([Key Words: ],meta.keywords_en_list,", ")
    first=false
  }
  show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
    #it.body() #box(width:1fr,it.fill) #context fmt(it.element.location())
  ]))
  if chapters.any(root){
    if not first{front-new()}
    heading([目　录],outlined:false,numbering:none)
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    outline(title:none,depth:2,indent:1.5em)
    first=false
  }

  if not first{front-new()}
  counter(page).update(1);[#metadata(none)<njnu-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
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
          block(above:0pt,below:0pt,inset:(bottom:6pt),cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))（续）],n:10.5pt,f:face))
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.5pt),..h.children.map(x=>strong(x)),
          table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    }
    f
  }
  show quote.where(block:true):set text(font:zh-kai)
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:6.09pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  set footnote.entry(separator:line(length:25%,stroke:.5pt))
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,justify:true)
  set footnote(numbering:i=>context {
    let ns=query(footnote)
    let n=ns.at(i - 1,default:none)
    let j=if n==none{1}else{ns.slice(0,i).filter(x=>x.location().page()==n.location().page()).len()}
    if j<=20{("①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters()).at(j - 1)}else{str(j)}
  })
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(xs,appendix:false)={
    let j=0
    if appendix and not xs.any(root){new();reset();j=1;heading(ap-title("A",[]),numbering:none)}
    let first=if appendix{xs.position(root)}else{none}
    for (idx,x) in xs.enumerate(){
      if first!=none and idx < first{continue}
      if root(x){
        new();reset();j+=1
        if appendix{
          let prefix=if idx==first{xs.slice(0,idx)}else{()}
          if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
          let h=heading(ap-title(numbering("A",j),x.body),numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((j,0))
          {set heading(numbering:(..xs)=>numbering("A.1",..xs.pos()));set figure(numbering:i=>numbering("A1",j,i));set math.equation(numbering:i=>[(#numbering("A.1",j,i))]);prefix.join()}
        }else{x}
      }else{
        let k=calc.max(1,j)
        let pat=if appendix{"A1"}else{"1.1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:i=>numbering(pat,k,i))
        set math.equation(numbering:i=>[(#numbering(if appendix{"A.1"}else{"1.1"},k,i))])
        x
      }
    }
  }
  series(chapters)
  if "appendix" in slots{series(nodes(slots.appendix),appendix:true)}
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:0pt))
  }
  if not blind and "acknowledgements" in slots{section([致谢],slots.acknowledgements)}
}
