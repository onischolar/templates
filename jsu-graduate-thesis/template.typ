#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let doctor=g("degree_type")=="博士"
  let degree=if doctor{[博士]}else{[硕士]}
  let campus=[江苏大学]
  let fixed=[#campus#degree#[]学位论文]
  let margin=(left:25mm,top:25mm,right:20mm,bottom:20mm)
  let hfont=zh-strong
  set document(title:meta.title,author:names)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let title-block(t,s,font:hfont)=align(center,text(t,font:font,size:s,weight:"bold"))
  let f(t,v)=if v!=""{block(above:8pt,below:3pt,grid(columns:(auto,1fr),column-gutter:5pt,t,v))}
  if not blind and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"))}
  page(paper:"a4",margin:margin,header:none,footer:none,{
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
    grid(columns:(1fr,1fr),column-gutter:18pt,
      f([分类号：],g("classification")),f([密级：],g("secrecy")),
      f([UDC：],g("udc")),if not blind and g("student_id")!=""{f([编号：],"10299"+g("student_id"))})
    v(43pt);title-block(fixed,24pt);v(29pt);title-block(meta.title,20pt)
    v(34pt)
    block(inset:(x:14mm),{
      f([学科（专业）：],g("discipline"))
      f([申请学位级别：],degree)
      if not blind{f([研究生姓名：],names.join("、"));f([指导教师及职称：],g("supervisor"))}
      f([论文提交日期：],g("deposit_date"));f([论文答辩日期：],g("defense_date"))
      f([学位授予单位：],campus);f([学位授予日期：],g("award_date"))
    })
  })
  if g("title_en")!=""{
    page(paper:"a4",margin:margin,header:none,footer:none,{
      set text(font:latin-serif,lang:"en",size:12pt)
      set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
      v(53pt)
      block(inset:(x:2em),title-block(upper(g("title_en")),20pt,font:latin-serif))
      v(44pt)
      block(inset:(x:14mm),{
        f([Discipline:],g("discipline_en"))
        f([Degree:],if g("degree_en")!=""{g("degree_en")}else if doctor{[Doctorate]}else{[Master’s degree]})
        if not blind{
          f([Author:],if g("author_en")!=""{g("author_en")}else{names.join(", ")})
          f([Supervisor:],g("supervisor_en"))
        }
        f([Submission date:],g("deposit_date"));f([Defense date:],g("defense_date"))
        f([Degree-granting institution:],[Jiangsu University]);f([Award date:],g("award_date"))
      })
    })
  }
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"))}
    else if "declaration" in slots{page(paper:"a4",margin:margin,header:none,footer:none,slots.declaration)}
    if g("ai_statement_pdf")!=""{oni-embed-pdf-pages(g("ai_statement_pdf"))}
  }
  let right-page()=calc.odd(here().page())
  let header=context align(center,text(if right-page(){fixed}else{meta.title},font:zh-serif,size:10.5pt))
  let foot(style)=context align(if right-page(){right}else{left},text(counter(page).display(style),font:latin-serif,size:10.5pt))
  set page(paper:"a4",margin:margin,header:header,footer:foot("I"))
  counter(page).update(1)
  show heading:set text(font:hfont,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:12pt,below:12pt,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:2):set block(above:9pt,below:6pt,sticky:true)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:3):set block(above:7pt,below:6pt,sticky:true)
  show heading.where(level:4):set text(size:12pt)
  let sec(t,c,listed:true)={pagebreak(weak:true);heading(t,numbering:none,outlined:listed);c}
  if "abstract" in slots{
    sec([摘　要],{
      slots.abstract
      if meta.keywords_list.len()>0{par([*关键词：*#meta.keywords_list.join("，")])}
    },listed:false)
  }
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    show heading:set text(font:latin-serif)
    sec([ABSTRACT],{
      slots.at("abstract-en")
      if meta.keywords_en_list.len()>0{par([*Keywords:* #meta.keywords_en_list.join(", ")])}
    },listed:false)
  }
  show outline.entry:set text(font:zh-serif,size:12pt)
  show outline.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  sec([目　录],outline(title:none,depth:3,indent:1em),listed:false)
  context{
    for (label,kind) in (([插图清单],image),([表格清单],table)){
      let q=figure.where(kind:kind,outlined:true)
      if query(q).len()>0{sec(label,outline(title:none,target:q),listed:false)}
    }
  }
  if "symbols" in slots{sec([注释表],slots.symbols,listed:false)}
  pagebreak(weak:true)
  set page(footer:foot("1"))
  counter(page).update(1)
  show figure.caption:set text(font:zh-kai,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(font:zh-kai,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(stroke:none,inset:(x:3pt,y:2.5pt),align:center+horizon)
  show figure.where(kind:table):f=>{
    show table:t=>{
      let a=t.children.at(0,default:none)
      if a!=none and a.func()==table.header and not t.children.any(k=>k.func()==table.hline){
        let cont=table.cell(colspan:a.children.len(),inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(inset:(bottom:5pt),align(center,[表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))（续）]))
        })
        table(columns:t.columns,table.header(cont,table.hline(stroke:1pt),..a.children,table.hline(stroke:.55pt)),..t.children.slice(1),table.hline(stroke:1pt))
      }else{t}
    }
    f
  }
  let content(c,appendix:false)={
    set heading(numbering:if appendix{
      (..nums)=>{let a=nums.pos();if a.len()==1{[附录 #numbering("A",a.first())]}else{numbering("A.1",..a)}}
    }else{"1.1"})
    let num(k,n)=if appendix{numbering("A",calc.max(1,k))+str(n)}else if k==0{str(n)}else{str(k)+"."+str(n)}
    let render(nodes,k)={
      show figure.where(kind:image):set figure(supplement:[图],numbering:n=>num(k,n))
      show figure.where(kind:table):set figure(supplement:[表],numbering:n=>num(k,n))
      set math.equation(numbering:n=>[(#num(k,n))],number-align:right,supplement:[式])
      nodes.join()
    }
    let k=0;let pending=()
    for node in (if c.func()==[].func(){c.children}else{(c,)}){
      if node.func()==heading and node.at("outlined",default:true) and node.at("depth",default:1)==1{
        render(pending,k)
        pending=();k+=1
        if not appendix or k>1{pagebreak(weak:true)}
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        node
      }else{pending.push(node)}
    }
    render(pending,k)
  }
  content(slots.body)
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
    sec([参考文献],render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt,hanging-indent:2em))
  }
  if not blind and "acknowledgements" in slots{sec([致谢],slots.acknowledgements)}
  if not blind and "publications" in slots{sec([在学期间发表的学术论文及其他科研成果],slots.publications)}
  if "appendix" in slots{
    pagebreak(weak:true)
    let app=slots.appendix
    let children=if app.func()==[].func(){app.children}else{(app,)}
    let root(n)=n.func()==heading and n.at("depth",default:1)==1
    let first=children.position(root)
    counter(heading).update(0)
    if first==none{
      heading([附录 A],numbering:none)
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      content(app,appendix:true)
    }else{
      let intro=children.slice(0,first)
      if intro.len()>0 and repr(intro.last().func())=="context"{intro.pop()}
      content(((children.at(first),)+intro+children.slice(first+1)).join(),appendix:true)
    }
  }
}
