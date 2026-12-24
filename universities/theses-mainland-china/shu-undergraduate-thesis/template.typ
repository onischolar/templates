#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let banner=[上海大学本科毕业论文（设计）]
  let font-head=(..latin-serif,..zh-sans)
  let margin=25.4mm
  let center-title(t,s:18pt,face:font-head)=align(center,text(t,font:face,size:s,weight:"bold"))
  set document(title:meta.title,author:names)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:11pt,spacing:11pt,justify:true)
  let page-header=align(left,text(banner,font:zh-serif,size:10.5pt))
  page(paper:"a4",margin:margin,header:none,footer:none,
    background:if blind{none}else{image("cover-art.png",width:100%,height:100%,fit:"cover")},{
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
    v(111pt)
    align(center,text([本科毕业论文（设计）],font:zh-serif,size:38pt))
    v(8pt)
    align(center,text([UNDERGRADUATE THESIS (PROJECT)],font:latin-serif,size:14pt))
    v(77pt)
    let row(t,x)=block(above:8pt,below:3pt,grid(columns:(6em,1fr),t,block(width:100%,stroke:(bottom:.55pt),inset:(bottom:2pt),if x!=""{x}else{h(1pt)})))
    block(width:100%,inset:(x:51pt),text(size:14pt,{
      row([题　　目：],meta.title)
      if not blind{
        v(9pt)
        row([学　　院：],g("college"));row([专　　业：],g("major"));row([学　　号：],g("student_id"))
        row([学生姓名：],names.join("、"));row([指导教师：],g("supervisor"));row([起讫日期：],g("period"))
      }
    }))
  })
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"))}
    else{
      page(paper:"a4",margin:margin,header:page-header,footer:none,{
        let sign(t)=block(width:100%,above:12pt,below:9pt,align(left,t))
        set par(first-line-indent:2em,leading:8pt,spacing:8pt,justify:true)
        block(above:19pt,below:11pt,[
          姓名：#names.join("、")　　学号：#g("student_id")          论文题目：#meta.title
        ])
        center-title([原 创 性 声 明],s:16pt);v(9pt)
        [本人声明：所呈交的论文是本人在指导教师指导下进行的研究工作。除了文中特别加以标注和致谢的地方外，论文中不包含其他人已发表或撰写过的研究成果。参与同一工作的其他同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。]
        sign([签名：　　　　　　　　　日期：])
        center-title([本论文使用授权说明],s:16pt);v(9pt)
        [本人完全了解上海大学有关保留、使用学位论文的规定，即：学校有权保留论文及送交论文复印件，允许论文被查阅和借阅；学校可以公布论文的全部或部分内容。]
        par([(保密的论文在解密后应遵守此规定)])
        sign([签名：　　　　　　　　指导教师签名：　　　　　　　　日期：])
      })
    }
    if "ai-disclosure" in slots{
      page(paper:"a4",margin:margin,header:page-header,footer:none,{
        center-title([关于AI工具使用的说明],s:16pt)
        v(11pt)
        slots.at("ai-disclosure")
      })
    }
  }
  let bottom(fmt)=context align(center,text(counter(page).display(fmt),font:latin-serif,size:10.5pt))
  set page(paper:"a4",margin:margin,header:page-header,footer:bottom("I"))
  counter(page).update(1)
  show heading:set text(font:font-head,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  show heading.where(level:1):set text(size:18pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:12pt,below:14pt,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:2):set block(above:9pt,below:7pt,sticky:true)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:3):set block(above:8pt,below:6pt,sticky:true)
  show heading.where(level:4):set text(size:12pt)
  let sec(t,c,listed:true)={pagebreak(weak:true);heading(t,numbering:none,outlined:listed);c}
  if "abstract" in slots{
    sec([摘　要],{
      set par(leading:8pt,spacing:8pt)
      slots.abstract
      if meta.keywords_list.len()>0{v(13pt);par([*关键词：*#meta.keywords_list.join("；")])}
    })
  }
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    show heading:set text(font:latin-serif)
    sec([ABSTRACT],{
      set par(leading:8pt,spacing:8pt)
      slots.at("abstract-en")
      if meta.keywords_en_list.len()>0{v(13pt);par([*Keywords:* #meta.keywords_en_list.join("; ")])}
    })
  }
  show outline.entry:set text(font:zh-serif,size:12pt)
  show outline.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  sec([目　录],outline(title:none,depth:3,indent:1em),listed:false)
  pagebreak(weak:true)
  set page(footer:bottom("1"))
  counter(page).update(1)
  show figure.caption:set text(font:font-head,size:12pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.caption:set figure.caption(separator:h(.9em))
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(stroke:none,inset:(x:4pt,y:3pt),align:center+horizon)
  show figure.where(kind:table):f=>{
    show table:t=>{
      let b=t.children.at(0,default:none)
      if b!=none and b.func()==table.header and not t.children.any(k=>k.func()==table.hline){
        table(columns:t.columns,table.header(table.hline(stroke:1pt),..b.children,table.hline(stroke:.55pt)),..t.children.slice(1),table.hline(stroke:1pt))
      }else{t}
    }
    f
  }
  show math.equation:set text(size:12pt)
  let nc=counter("shu-note")
  let marker(n)={
    nc.step()
    context{
      let i=nc.get().first()
      let target=label("shu-endnote-"+str(i))
      [#metadata((i:i,body:n.body)) <shu-note>#link(target,super([[#i]]))]
    }
  }
  let to-end(x)={
    let f=x.func()
    if f==footnote{marker(x)}
    else if f==[].func(){x.children.map(to-end).join()}
    else if f==par{par(to-end(x.body))}
    else if f==strong{strong(to-end(x.body))}
    else if f==emph{emph(to-end(x.body))}
    else if f==link{link(x.dest,to-end(x.body))}
    else{x}
  }
  let body(c,appendix:false)={
    let prefix(k)=if appendix{numbering("A",k)}else{str(k)}
    set heading(numbering:if appendix{"A.1"}else{"1.1"})
    let render(nodes,k,s)={
      let n(x)=if k==0{str(x)}else{prefix(k)+"."+str(x)}
      show figure.where(kind:image):set figure(supplement:[图],numbering:n)
      show figure.where(kind:table):set figure(supplement:[表],numbering:n)
      set math.equation(numbering:x=>if s==0{[(#n(x))]}else{[(#n(s).#x)]},number-align:right,supplement:[式])
      nodes.map(to-end).join()
    }
    let k=0;let s=0;let pending=()
    for node in (if c.func()==[].func(){c.children}else{(c,)}){
      if node.func()==heading and node.at("outlined",default:true) and node.at("depth",default:1)<=2{
        render(pending,k,s)
        pending=()
        let l=node.at("depth",default:1)
        if l==1{
          if not appendix or k>0{pagebreak(weak:true)}
          k+=1;s=0
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
        }else{s+=1}
        counter(math.equation).update(0)
        if node.body==[结论]{heading(node.body,numbering:none)}else{node}
      }else{pending.push(node)}
    }
    render(pending,k,s)
  }
  body(slots.body)
  if slots.at("bibliography",default:none) not in (none,[],[ ]){
    sec([参考文献],render-bib(slots.bibliography,size:12pt,leading:11pt,entry-spacing:11pt,hanging-indent:12.7mm))
  }
  context{
    let notes=query(<shu-note>)
    if notes.len()>0{
      sec([注释],{
        set par(first-line-indent:0pt,hanging-indent:12.7mm,leading:11pt,spacing:11pt)
        for n in notes{
          let i=n.value.i
          [#par([#link(n.location(),[[#i]]) #n.value.body])#label("shu-endnote-"+str(i))]
        }
      })
    }
  }
  if "appendix" in slots{sec([附　录],{counter(heading).update(0);body(slots.appendix,appendix:true)})}
  if not blind and "acknowledgements" in slots{sec([致　谢],slots.acknowledgements)}
}
