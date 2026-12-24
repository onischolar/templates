#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let sheet=(paper:"a4",margin:(left:25mm,right:20mm,top:25mm,bottom:20mm))
  let face=latin-serif+zh-serif
  let g(k)=meta.at(k,default:"")
  let anonymous=meta.is_blind
  let p(k)=if anonymous{""}else{g(k)}
  let ns=if anonymous{()}else{meta.authors.map(a=>a.name)}
  let author=ns.join("、")
  let eng=true
  let chapter(..xs)=if xs.pos().len()==1{[第#numbering("一",xs.pos().first())章]}else{numbering("1.1",..xs.pos())}
  let root(x)=x.func()==heading and x.at("depth",default:x.at("level",default:1))==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let split-caption(c)={
    let before=[];let after=none
    for x in nodes(c){
      if after!=none{after+=x}
      else if x.func()==text and x.text.contains("｜"){
        let v=x.text.split("｜")
        before+=text(v.first());after=text(v.slice(1).join("｜"))
      }else{before+=x}
    }
    (before,after)
  }
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let stamp(loc)={
    let start=query(<njau-body>).at(0,default:none)
    if start!=none and loc.page()>=start.location().page(){"1"}else{"I"}
  }
  let blank(p)=query(<njau-before-recto>).zip(query(<njau-after-recto>)).any(((a,b))=>a.location().page() < p and p < b.location().page())
  let folio=context if not blank(here().page()){cen(counter(page).display(stamp(here())),n:9pt)}
  show:oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let under(x)=block(width:100%,inset:(bottom:3pt),stroke:(bottom:.4pt),cen(x,n:16pt))
  let back()=leaf(box(width:0pt,height:0pt))
  leaf({
    align(center,image("wordmark.png",width:111mm));v(12pt)
    cen(if eng{[本科生毕业设计]}else{[本科生毕业论文（设计）]},n:30pt,font:zh-kai,w:"bold")
    v(1fr);align(center,image("seal.jpg",width:32mm));v(1fr)
    let rows=(("题　目：",meta.title),("姓　名：",author),("学　院：",p("department")),
      ("专　业：",p("major")),("班　级：",p("class_group")),("学　号：",p("student_id")),
      ("指导教师：",[#p("advisor")　职称：#p("advisor_title")]))
    align(center,grid(columns:(auto,99mm),column-gutter:8pt,row-gutter:10pt,
      ..rows.map(((k,v))=>(text(k,size:16pt,font:zh-kai),under(v))).flatten()))
    v(1fr);cen(g("date"),n:16pt,font:zh-kai);v(6pt);cen([南京农业大学教务处制],n:16pt,font:zh-kai)
  })
  if eng{back()}
  if not anonymous{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else if "declaration" in slots{leaf({
      cen([论文原创性声明及版权授权书],n:18pt,font:zh-sans,w:"bold");v(15pt);slots.declaration
      v(18pt);[学生签名：　　　　　　年　月　日];v(10pt);[指导教师签名：　　　　年　月　日]
    })}
    if eng and (g("statement_pdf")!="" or "declaration" in slots){back()}
  }
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:if l>=3{face}else{zh-sans},weight:if l>=3{"regular"}else{"bold"},size:(16pt,14pt,12pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(above:6pt,below:8pt,sticky:true,it))
  }
  let new()=pagebreak(weak:true)
  let recto()={[#metadata(none)<njau-before-recto>];pagebreak(weak:true,to:"odd");[#metadata(none)<njau-after-recto>]}
  let title(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  let kw(tag,x,sep,f,gap)=if x.len()>0{
    v(gap);block({set par(first-line-indent:0pt,justify:false);text(tag,font:f,size:14pt,weight:"bold");x.join(sep)})
  }
  let body=nodes(slots.body)
  let header=cen(if eng{[南京农业大学工学院毕业设计]}else{[南京农业大学本科毕业论文（设计）]},n:9pt)
  let contents()={
    if body.any(root){
      cen([目　　录],n:16pt,font:zh-sans,w:"bold");v(15pt)
      show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
        #it.body()#h(.35em)#box(width:1fr,it.fill)#h(.35em)#context numbering(stamp(it.element.location()),..counter(page).at(it.element.location()))
      ]))
      outline(title:none,depth:3,indent:2em)
      if not eng{new()}
    }
  }
  let cn-abstract()={
    cen(meta.title,n:18pt,font:zh-sans,w:"bold")
    cen([摘要],n:16pt,font:zh-sans,w:"bold");v(8pt)
    slots.abstract;kw([关键词：],meta.keywords_list,"；",zh-sans,12pt)
  }
  let en-abstract()={
    cen(upper(g("title_en")),n:16pt,font:latin-serif,w:"bold")
    cen([ABSTRACT],n:14pt,font:latin-serif,w:"bold");v(8pt)
    slots.at("abstract-en");kw([KEY WORDS: ],meta.keywords_en_list.map(lower),"; ",latin-serif,24pt)
  }
  set page(..sheet,header:none,footer:folio,footer-descent:4mm,numbering:none)
  counter(page).update(1)
  if eng{contents();recto()}
  if "abstract" in slots{cn-abstract();new()}
  if "abstract-en" in slots{en-abstract();new()}
  if not eng{contents()}
  if "symbols" in slots{title([符号说明],slots.symbols);new()}
  if g("catalogs")==true{
    title([插图和附表清单],{
      outline(title:none,target:figure.where(kind:image))
      outline(title:none,target:figure.where(kind:table))
    },listed:false);new()
  }
  set page(..sheet,header:header,header-ascent:5mm,footer:folio,footer-descent:4mm,numbering:none)
  counter(page).update(1);[#metadata(none)<njau-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:latin-serif.slice(0, -2) + zh-sans,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:it=>{
    let (cn,en)=split-caption(it.body)
    if en==none or it.numbering==none{it}
    else{context {
      let n=it.counter.display(it.numbering)
      let table-cap=it.kind==table
      let zh=if table-cap{"表"}else{"图"}
      let english=if table-cap{"Tab."}else{"Fig."}
      cen([#zh #n#h(.5em)#cn],n:10.5pt,font:latin-serif.slice(0, -2) + zh-sans,w:"bold")
      cen([#english #n#h(.5em)#en],n:10.5pt,font:latin-serif.slice(0, -2) + zh-sans,w:"bold")
    }}
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(width:100%,inset:(bottom:5pt),cen([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],n:10.5pt,font:zh-sans,w:"bold"))
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.2pt),..h.children,
          table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right,numbering:n=>[（#n）])
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  set footnote.entry(separator:line(length:52.5mm,stroke:1pt))
  set footnote(numbering:i=>context {
    let ns=query(footnote)
    let n=ns.at(i - 1,default:none)
    let j=if n==none{1}else{ns.slice(0,i).filter(x=>x.location().page()==n.location().page()).len()}
    if j<=20{("①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters()).at(j - 1)}else{str(j)}
  })
  let series(xs,app:false)={
    let i=0
    for x in xs{
      if root(x){
        new()
        i+=1
        counter(math.equation).update(0);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
        if app{
          let h=heading([附录 #numbering("A",i)　#x.body],level:2,numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
        }else{x}
      }else{
        let j=calc.max(i,1)
        let f=if app{"A-1"}else{"1-1"}
        set math.equation(numbering:k=>[（#numbering(f,j,k)）])
        set figure(numbering:k=>numbering(f,j,k))
        x
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    title([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:7pt,entry-spacing:0pt))
  }
  if "appendix" in slots{
    new();let xs=nodes(slots.appendix)
    let k=xs.position(root)
    if k==none{heading([附录],numbering:none);series(xs,app:true)}
    else{
      let xs=if k>0{
        let pre=xs.slice(0,k)
        let anchor=if pre.len()>0 and repr(pre.last().func())=="context"{(pre.pop(),)}else{()}
        anchor+(xs.at(k),)+pre+xs.slice(k+1)
      }else{xs}
      series(xs,app:true)
    }
  }
  if not anonymous{
    if "publications" in slots{title([相关的学术成果目录],slots.publications)}
    if "acknowledgements" in slots{title([致谢],slots.acknowledgements)}
  }
}
