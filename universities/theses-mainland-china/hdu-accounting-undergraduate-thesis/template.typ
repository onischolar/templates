#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let sheet=(paper:"a4",margin:(top:30mm,bottom:20mm,left:40mm,right:20mm))
  let face=latin-serif+zh-serif
  let g(k)=meta.at(k,default:"")
  let anonymous=meta.is_blind
  let p(k)=if anonymous{""}else{g(k)}
  let ns=if anonymous{()}else{meta.authors.map(a=>a.name)}
  let author=ns.join("、")
  let acc=true
  let itmo=false
  let ce=not acc and not itmo
  let year=if g("year")!=""{g("year")}else{"2027"}
  let humanities=acc or (ce and g("humanities")==true)
  let chapter(..x)={
    let a=x.pos();let n=a.last()
    if not humanities{numbering("1.1",..a)}
    else if a.len()==1{[#numbering("一",n)、]}
    else if a.len()==2{[（#numbering("一",n)）]}
    else if a.len()==3{[#n.]}else{[（#n）]}
  }
  let root(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,c)
  let front-sheet=(paper:"a4",margin:(top:30mm,bottom:20mm,left:30mm,right:20mm))
  let body-sheet=if acc{(paper:"a4",margin:(top:25mm,bottom:25mm,left:30mm,right:25mm))}else{sheet}
  let printhead=if itmo{"杭州电子科技大学本科毕业设计（论文）"}else if acc{"杭州电子科技大学本科毕业论文（设计）"}else{"杭州电子科技大学继续教育学院本科毕业论文"}
  let hdr=if anonymous{none}else{cen(printhead,n:10.5pt)}
  let folio=context cen(if itmo{[- #counter(page).display("1") -]}else{counter(page).display("1")},n:10.5pt,font:latin-serif)
  let title-cn=if g("subtitle")==""{meta.title}else{[#meta.title#linebreak()——#g("subtitle")]}
  show: oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:0pt,justify:true)
  let under(x)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:.4pt),cen(x,n:15pt,font:zh-kai,w:if acc{"bold"}else{"regular"}))
  page(..front-sheet,header:none,footer:none,numbering:none,{
    v(13mm)
    if ce{cen([杭州电子科技大学继续教育学院],n:28pt,w:"bold")}
    else{align(center,image("wordmark.png",width:if itmo{98.21mm}else{114.94mm}));v(11pt)}
    cen(if ce{[本科毕业论文]}else if acc{[本科毕业论文(设计)]}else{[本科毕业设计（论文）]},n:if itmo{35pt}else if acc{26pt}else{28pt},w:"bold")
    v(6pt);cen([（#year 届）],n:if acc{16pt}else{22pt},w:"bold")
    v(1fr)
    let place=if ce{("站点名称",p("teaching_site"))}else{("学　　院",if anonymous{""}else if acc{"会计学院"}else{"圣光机学院"})}
    let group=if ce{()}else{(("班　　级",p("class_group")),)}
    let rows=(("题　　目",title-cn),place,("专　　业",g("major")))+group+(
      ("学　　号",p("student_id")),("学生姓名",author),("指导教师",p("advisor")),
      (if acc{"递交日期"}else{"完成日期"},g("date")))
    align(center,grid(columns:(auto,90mm),column-gutter:9pt,row-gutter:9pt,
      ..rows.map(((k,v))=>(text(k,size:15pt,weight:"bold"),under(v))).flatten()))
    v(1fr)
  })
  if not anonymous{
    if p("statement_pdf")!=""{oni-embed-pdf-pages(p("statement_pdf"),pages:(1,))}
    else{page(..front-sheet,header:if ce{none}else{hdr},header-ascent:10mm,footer:none,numbering:none,{
      v(26mm);cen([诚 信 承 诺],n:18pt,font:zh-sans,w:"bold");v(21pt)
      {set text(size:14pt);[我谨在此承诺：本人所写的毕业论文《#title-cn》均系本人独立完成，没有抄袭行为，凡涉及其他作者的观点和材料，均作了注释，若有不实，后果由本人承担。]}
      v(26pt)
      align(right,text([承诺人（签名）：　　　　　#linebreak()　　　年　　月　　日],font:zh-sans,size:15pt,weight:"bold"))
    })}
  }
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:latin-serif.slice(0, -2) + zh-sans,weight:"bold",size:(16pt,14pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(above:if l==1{32pt}else{6pt},below:if l==1{32pt}else{6pt},sticky:true,[
      #if l>1 and humanities{h(2em)}#it
    ]))
  }
  let new()=pagebreak(weak:true)
  let title(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  let kw(tag,x,sep,f)=if x.len()>0{
    v(20pt);block({set par(first-line-indent:0pt,justify:false);text(tag,font:f,size:12pt,weight:"bold");x.join(sep)})
  }
  let clean(s)=if s.func()==[].func(){s.children.map(clean).join()}else if (figure,table,image,footnote,math.equation).contains(s.func()){[]}else{s}
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let body=nodes(slots.body)
  set page(..front-sheet,header:if ce{none}else{hdr},header-ascent:10mm,footer:none,numbering:none)
  if "abstract" in slots{title([摘　要],{clean(slots.abstract);kw([关键词：],meta.keywords_list,"；",zh-sans)},listed:false)}
  if "abstract-en" in slots{
    title(text([ABSTRACT],font:latin-serif),{
      set text(font:latin-serif)
      clean(slots.at("abstract-en"))
      kw([Keywords: ],if acc{meta.keywords_en_list}else{meta.keywords_en_list.map(lower)},if acc{", "}else{"; "},latin-serif)
    },listed:false)
  }
  if body.any(root){
    new();heading([目　录],numbering:none,outlined:false)
    show outline.entry:it=>block(above:0pt,below:0pt,{
      set par(first-line-indent:0pt,leading:8pt)
      link(it.element.location(),it.indented(it.prefix(),[
        #it.body()#h(.3em)#box(width:1fr,it.fill)#h(.3em)#context numbering("1",..counter(page).at(it.element.location()))
      ]))
    })
    outline(title:none,depth:3,indent:1em);new()
  }
  new()
  set page(..body-sheet,header:if itmo{hdr}else{none},header-ascent:if acc{5mm}else{10mm},footer:folio,footer-descent:10mm,numbering:none)
  counter(page).update(1);counter(heading).update(0)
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
          block(width:100%,inset:(bottom:5pt),align(right,text([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],size:10.5pt)))
        })
        table(columns:(1fr,)*n,
          table.header(repeat,table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:if acc{9pt}else{10.5pt})
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right,numbering:n=>[（#n）])
  show math.equation:set par(leading:0pt)
  show math.equation.where(block:true):set text(size:10.5pt)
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
        new();i+=1
        if not acc or app{
          counter(math.equation).update(0);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
        }
        if app{
          let h=heading([附录 #numbering("A",i)　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
        }else{x}
      }else{
        let j=calc.max(i,1)
        let f=if app{"A-1"}else{"1-1"}
        if not acc or app{
          set math.equation(numbering:k=>[（#numbering(f,j,k)）])
          set figure(numbering:k=>numbering(f,j,k))
          x
        }else{x}
      }
    }
  }
  let thanks()=if not anonymous and "acknowledgements" in slots{title([致谢],slots.acknowledgements)}
  series(body)
  if itmo{thanks()}
  if slots.bibliography!=none and slots.bibliography!=[]{
    new();heading([参考文献],numbering:none)
    render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:0pt)
  }
  if not itmo{thanks()}
  if "appendix" in slots{
    new()
    let xs=nodes(slots.appendix)
    if not xs.any(root){heading([附录],numbering:none)}
    series(xs,app:true)
  }
  if not anonymous and not ce and p("process_pdf")!=""{
    new();oni-embed-pdf-pages(p("process_pdf"),pages:range(1,calc.max(1,meta.at("process_pages",default:1))+1))
  }
}
