#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let sheet=(paper:"a4",margin:25mm)
  let face=latin-serif+zh-serif
  let g(k)=meta.at(k,default:"")
  let anonymous=meta.is_blind
  let names=if anonymous{()}else{meta.authors.map(a=>a.name)}
  let root(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cn(n)=numbering("一",n)
  let chapter(..xs)={
    let l=xs.pos().len();let n=xs.pos().last()
    if l==1{[#cn(n)、]}else if l==2{[（#cn(n)）]}
    else if l==3{[#n.#h(1em)]}else if l==4{[（#n）]}else{
      ("①","②","③","④","⑤","⑥","⑦","⑧","⑨","⑩").at(n - 1,default:[（#n）])
    }
  }
  let cen(body,n:16pt,font:zh-sans)=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:5pt,justify:false)
    text([#body],size:n,font:font,weight:"bold")
  })
  let new()=pagebreak(weak:true)
  show:oni-academic-defaults
  set page(..sheet,numbering:none,header:none,footer:none)
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:2pt,spacing:0pt,justify:true)
  {
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    v(25mm)
    cen([中国传媒大学高等教育自学考试])
    v(10pt);cen([本科毕业论文])
    v(1fr);cen(meta.title);v(1fr)
    if not anonymous{
      align(center,grid(columns:(8em,80mm),row-gutter:12pt,
        [准考证号：],[#g("student_id")],[专业名称：],[#g("major")],
        [考生姓名：],[#names.join("、")],[指导教师：],[#g("advisor")]))
    }
    v(1fr)
  }
  new()
  if not anonymous{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{
      cen([独创性声明]);v(20pt)
      [本人声明所呈交的论文是本人在导师指导下进行的研究工作及取得的研究成果。尽我所知，除了文中特别加以标注和致谢中所罗列的内容以外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得中国传媒大学或其他教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。申请学位论文与资料若有不实之处，本人承担一切相关责任。]
      v(20pt);[本人签名：　　　　　　　　日期：　　　　　　　　]
    }
    new()
  }
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:zh-sans,size:(16pt,14pt,12pt).at(l - 1,default:12pt),weight:"bold")
    set par(first-line-indent:0pt,leading:3pt,spacing:0pt,justify:false)
    align(if it.numbering==none{center}else{left},block(above:8pt,below:6pt,sticky:true,if it.numbering==none{it.body}else{it}))
  }
  let title(t,c,listed:true)={
    new()
    if listed{heading(t,outlined:true,numbering:none)}else{cen(t)}
    v(12pt);c
  }
  set par(first-line-indent:(amount:2em,all:true),leading:2pt,spacing:2pt,justify:true)
  let body=nodes(slots.body)
  set page(..sheet,numbering:none,header:none,footer:context align(center,text(counter(page).display("1"),size:10.5pt)))
  counter(page).update(1)
  if "abstract" in slots{
    title([中文摘要],{
      slots.abstract
      if meta.keywords_list.len()>0{
        v(7pt);block({set par(first-line-indent:0pt);text([关键词],font:zh-sans,weight:"bold");[：#meta.keywords_list.join("；")]})
      }
    })
  }
  if "abstract-en" in slots{title([Abstract],slots.at("abstract-en"),listed:false)}
  if body.any(root){title([目　录],outline(title:none,depth:2,indent:1em),listed:false)}
  new()
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh-kai,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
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
    for x in items{
      if root(x){
        reset();n+=1
        if appendix{
          let h=heading([附录 #numbering("A",n)　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
        }else{x}
      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A-1"}else{"1-1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>numbering(f,i,k))
        set math.equation(numbering:k=>[(#numbering(f,i,k))])
        x
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    title([参考文献],render-bib(slots.bibliography,size:12pt,leading:11pt,entry-spacing:0pt))
  }
  if not anonymous and "acknowledgements" in slots{title([致　谢],slots.acknowledgements)}
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    let first=xs.position(root)
    if first==none{title([附　录],[]);reset();series(xs,appendix:true)}
    else{
      new()
      let intro=xs.slice(0,first)
      if intro.len()>0 and repr(intro.last().func())=="context"{intro.pop()}
      series((xs.at(first),)+intro+xs.slice(first+1),appendix:true)
    }
  }
}
