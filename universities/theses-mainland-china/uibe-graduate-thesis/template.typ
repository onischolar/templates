#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let ug=false
  let face=latin-serif+zh-serif
  let sans=latin-sans+zh-sans
  let sheet=(paper:"a4",margin:(x:31mm,y:36mm))
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{"XX"}else{g(k)}
  let phd=not ug and g("doctoral")==true
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let degree=if ug{"本科毕业论文（设计）"}else if phd{"博士学位论文"}else{"硕士学位论文"}
  let col=if ug{none}else if phd{rgb("#f7c477")}else if g("degree_type")=="专业学位"{rgb("#e8efdf")}else if g("degree_type")=="同等学力"{rgb("#f8e4e8")}else{rgb("#fff3c9")}
  let leaf(c,fill:none)=page(..sheet,header:none,footer:none,numbering:none,fill:fill,c)
  let back()=if g("duplex_print")==true{leaf([])}
  let cen(c,n:16pt,f:sans,w:"bold")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:5pt,justify:false)
    text([#c],size:n,font:f,weight:w)
  })
  let fields(rows,f:face)=grid(columns:(38mm,1fr),row-gutter:10pt,align:left+horizon,
    ..rows.map(((k,v))=>(text(k,font:f,size:16pt,weight:"bold"),block(width:100%,stroke:(bottom:.5pt),
      inset:(bottom:3pt),text([#v],font:f,size:16pt,weight:"bold")))).flatten())
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.depth==1
  let new()=pagebreak(weak:true)
  let chapter(..xs)={
    let a=xs.pos();let n=a.last()
    if a.len()==1{[第 #n 章]}else if a.len() < 4{numbering("1.1",..a)}else if ug and a.len()==4{[（#n）]}
    else if not ug and a.len()==4{numbering("1.",n)}
    else if not ug and a.len()==5{[(#n)]}
    else{"①②③④⑤⑥⑦⑧⑨⑩".clusters().at(n - 1,default:str(n))}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:10pt,spacing:10pt,justify:true)
  if ug and not blind and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,));back()}
  leaf({
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    if g("classification")!=""{align(right,text([#g("classification")],size:16pt,font:sans,weight:"bold"))}
    align(right,[学校代码：10036])
    v(1fr)
    if not blind{align(center,image("school.png",width:118mm))}else{cen([对外经济贸易大学],n:27pt,f:face)}
    v(14pt);cen(degree,n:25pt)
    v(.75fr);cen(meta.title,n:22pt);v(.65fr)
    let rows=if ug or phd{()}else{(("学位类型",g("degree_type")),)}
    align(center,block(width:117mm,fields(rows+(("论文作者",if blind{"XX"}else{names.join("、")}),("学　　号",p("student_id")),
      ("培养单位",p("college")),("专业名称",g("major")),("指导教师",p("advisor"))))))
    v(.8fr);cen(g("date"),n:16pt)
  },fill:if ug{none}else{col});back()
  leaf({
    v(1fr)
    if ug{
      cen([University of International Business and Economics],n:20pt,f:latin-serif)
      v(12pt);cen([Undergraduate Thesis],n:20pt,f:latin-serif);v(.5fr)
    }
    cen(g("title_en"),n:22pt,f:latin-sans)
    if ug{
      v(.8fr)
      fields((("Author",p("student_en")),("Student ID",p("student_id")),("School",p("college_en")),("Discipline",g("major_en")),("Supervisor",p("advisor_en"))),f:latin-serif)
      v(.8fr);cen(g("date_en"),n:16pt,f:latin-serif)
    }
    v(1fr)
  });back()
  if not blind{
    for (field,slot,title) in (("original_pdf","declaration",[学位论文原创性声明]),("copyright_pdf","copyright",[学位论文版权使用授权书]),("ai_pdf","ai-statement",[人工智能技术使用声明])){
      if g(field)!=""{oni-embed-pdf-pages(g(field),pages:(1,));back()}
      else if slot in slots{
        let actual=if ug and slot=="declaration"{[毕业论文（设计）原创性声明]}
          else if ug and slot=="copyright"{[毕业论文（设计）版权使用授权书]}else{title}
        leaf({cen(actual);v(22pt);slots.at(slot)});back()
      }
    }
    if not ug and g("spine")==true{
      leaf(align(center+horizon,block(height:197mm,width:18mm,{
        for c in meta.title.clusters(){cen(c,n:14pt,f:zh-fangsong,w:"regular")}
        v(1fr)
        for c in names.join("、").clusters(){cen(c,n:14pt,f:zh-fangsong,w:"regular")}
        v(1fr);for c in "对外经济贸易大学".clusters(){cen(c,n:14pt,f:zh-fangsong,w:"regular")}
      })))
    }
  }
  let folio(loc)=numbering(if query(<uibe-body>).any(x=>x.location().page()<=loc.page()){"1"}else{"I"},..counter(page).at(loc))
  let foot=context cen(folio(here()),n:9pt,f:latin-serif,w:"regular")
  set heading(numbering:chapter)
  show heading:it=>{
    let l=it.level
    set text(font:sans,size:(16pt,14pt,12pt).at(l - 1,default:12pt),weight:if l==1{"bold"}else{"regular"})
    set par(first-line-indent:0pt,spacing:0pt,leading:8pt,justify:false)
    align(if l<=2{center}else{left},block(sticky:true,above:if l==1{20pt}else{6pt},below:if l==1{20pt}else{6pt},
      inset:(left:if l==3{2em}else{0pt}),it))
  }
  let section(t,c,track:true)={new();heading(t,outlined:track,numbering:none);c}
  let kw(t,x,sep)=if x.len()>0{v(8pt);block({set par(first-line-indent:0pt);text(t,font:sans,weight:"bold");x.join(sep)})}
  let ap-title(letter,c)=[附　　录 #letter #c]
  let chapters=nodes(slots.body)
  set page(..sheet,header:none,footer:foot,footer-descent:15mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{section([摘　　要],{slots.abstract;kw([关键词：],meta.keywords_list,"；")},track:false)}
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    section([ABSTRACT],{slots.at("abstract-en");kw([KEY WORDS: ],meta.keywords_en_list,"; ")},track:false)
  }
  if chapters.any(root){
    new();heading([目　　录],outlined:false,numbering:none)
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),font:sans,size:if ug{if it.level==1{14pt}else{12pt}}else{if it.level==1{12pt}else{10.5pt}})
      #box(width:1fr,it.fill) #context folio(it.element.location())
    ]))
    set text(font:sans,size:if ug{12pt}else{10.5pt});set par(first-line-indent:0pt,leading:if ug{10pt}else{11.5pt},spacing:0pt)
    outline(title:none,depth:3,indent:1em)
  }
  new();counter(page).update(1)
  [#metadata(none)<uibe-body>]
  set figure.caption(separator:h(2em))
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
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{block(width:100%,inset:(bottom:5pt),{
          cen([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],n:10.5pt,f:face)
        })})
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
    for x in xs{
      if root(x){
        new();reset();j+=1
        if appendix{
          let h=heading(ap-title(numbering("A",j),x.body),numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((j,0))
        }else if x.body==[结论]{
          let h=heading(x.body,numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
        }else{x}
      }else{
        let k=calc.max(1,j)
        let pat=if appendix{"A1"}else{"1.1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:i=>numbering(pat,k,i))
        set math.equation(numbering:i=>[(#numbering(if appendix{"A1"}else{"1.1"},k,i))])
        x
      }
    }
  }
  series(chapters)
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],{
      let entries=slots.bib_entries;if entries.len()==0{render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:0pt)}
      else{render-bib(slots.bibliography,size:10.5pt,
        leading:2.6pt,entry-spacing:0pt,hanging-indent:2em)}
    })
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix);let k=xs.position(root)
    if k==none{series(xs,appendix:true)}else{
      let last=xs.slice(0,k).enumerate().filter(((_,x))=>x not in ([],[ ]) and x.func()!=parbreak).map(x=>x.first()).last(default:none)
      let at=if last!=none and xs.at(last).func()==(context []).func(){last}else{k}
      series(xs.slice(at,k)+(xs.at(k),)+xs.slice(0,at)+xs.slice(k+1),appendix:true)
    }
  }
  if not blind and "acknowledgements" in slots{section([致　　谢],slots.acknowledgements)}
  if not ug and not blind and ("biography" in slots or "publications" in slots){
    section([个人简历及在学期间科研成果],{
      slots.at("biography",default:[]);parbreak();slots.at("publications",default:[])
    })
  }
  if ug and not blind{if g("back_pdf")!=""{oni-embed-pdf-pages(g("back_pdf"),pages:(1,))}else{leaf([])}}
}
