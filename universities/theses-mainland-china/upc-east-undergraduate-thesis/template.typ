#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let margins=25mm
  let label=[中国石油大学（华东）本科毕业设计(论文)]
  let heading-font=(..latin-serif,..zh-sans)
  let subtitle(k,font:heading-font)=if g(k)!=""{block(above:4pt,align(right,text([——#g(k)],font:font,size:16pt)))}
  let title-block(t,size:16pt,font:heading-font)=align(center,text(t,font:font,size:size,weight:"bold"))
  set document(title:meta.title,author:names)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  page(paper:"a4",margin:margins,header:none,footer:none,{
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
    v(66pt)
    title-block([本 科 毕 业 设 计（论文）],size:36pt)
    v(28pt)
    block(width:100%,inset:(x:11mm),{
      set text(font:heading-font,size:18pt,weight:"bold")
      grid(columns:(auto,1fr),column-gutter:5pt,[题 目：],meta.title)
      subtitle("subtitle")
    })
    if not blind{
      v(32pt)
      let value(k)=g(k)
      let f(a,b)=if b!=""{block(above:7pt,below:4pt,grid(columns:(5em,1fr),column-gutter:3pt,a,b))}
      block(width:100%,inset:(x:14mm),{
        set text(font:zh-fangsong,size:16pt)
        set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
        f([姓　名：],names.join("、"))
        f([学　号：],value("student_id"))
        f([学　院：],value("college"))
        f([专　业：],value("major"))
        f([指导教师：],value("supervisor"))
      })
    }
    if g("deposit_date")!=""{v(30pt);align(center,text(g("deposit_date"),font:zh-fangsong,size:16pt))}
  })
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"))}
    else{
      page(paper:"a4",margin:margins,header:none,footer:none,{
        set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
        let sign(first,second)=block(width:100%,above:13pt,below:8pt,{
          grid(columns:(1fr,1fr),first,second)
          v(10pt)
          grid(columns:(1fr,1fr),[年　月　日],[年　月　日])
        })
        title-block([学位论文原创性声明])
        v(9pt)
        [本人所提交的学位论文《#meta.title》，是在导师的指导下，独立进行研究工作所取得的原创性成果。除文中已经注明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的研究成果。对本文的研究做出重要贡献的个人和集体，均已在文中标明。]
        par([本声明的法律后果由本人承担。])
        sign([论文作者（签名）：],[指导教师确认（签名）：])
        v(14pt)
        title-block([学位论文版权使用授权书])
        v(9pt)
        [本学位论文作者完全了解中国石油大学（华东）有权保留并向国家有关部门或机构送交学位论文的复印件和磁盘，允许论文被查阅和借阅。本人授权中国石油大学（华东）可以将学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或其他复制手段保存、汇编学位论文。]
        sign([论文作者（签名）：],[指导教师（签名）：])
      })
    }
  }
  let hdr(t)=block(width:100%,inset:(bottom:3pt),{
    align(center,text(t,font:zh-kai,size:10.5pt))
    v(2pt);line(length:100%,stroke:.45pt)
  })
  let header-mark(t)=[#metadata(t) <upc-header>]
  let running=context{
    let p=here().page()
    let q=query(<upc-header>).filter(x=>x.location().page()<=p).at(-1,default:none)
    hdr(if q==none{label}else{q.value})
  }
  set page(paper:"a4",margin:margins,header:running,footer:none,header-ascent:5mm)
  let special(t,s,listed:false)={
    pagebreak(weak:true)
    header-mark(label)
    heading(t,numbering:none,outlined:listed)
    s
  }
  show heading:set text(font:heading-font,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:9pt,below:15pt,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:2):set block(above:9pt,below:6pt,sticky:true)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:3):set block(above:6pt,below:5pt,sticky:true)
  show heading.where(level:4):set text(font:zh-serif,size:12pt,weight:"regular")
  show heading.where(level:4):set pad(left:2em)
  if "abstract" in slots{
    title-block(meta.title,size:18pt)
    subtitle("subtitle")
    heading([摘　要],numbering:none,outlined:false)
    slots.abstract
    if meta.keywords_list.len()>0{v(12pt);par([#strong([关键词：])#meta.keywords_list.join("；")])}
  }
  if "abstract-en" in slots{
    pagebreak(weak:true)
    set text(font:latin-serif,lang:"en")
    if g("title_en")!=""{title-block(g("title_en"),size:18pt,font:latin-serif)}
    subtitle("subtitle_en",font:latin-serif)
    heading([Abstract],numbering:none,outlined:false)
    slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{
      v(12pt);pad(left:2em,grid(columns:(auto,1fr),column-gutter:3pt,[*Keywords:*],meta.keywords_en_list.join("; ")))
    }
  }
  show outline.entry:set text(font:zh-serif,size:12pt)
  show outline.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  special([目　录],outline(title:none,depth:3,indent:2em))
  pagebreak(weak:true)
  set page(footer:context align(center,text(font:latin-serif,size:10.5pt,counter(page).display("1"))),footer-descent:5mm)
  counter(page).update(1)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:set align(center)
  show figure.caption:set figure.caption(separator:h(1em))
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(stroke:none,inset:(x:3pt,y:2.5pt),align:center+horizon)
  show figure.where(kind:table):f=>{
    show table:t=>{
      let a=t.children.at(0,default:none)
      if a!=none and a.func()==table.header and not t.children.any(k=>k.func()==table.hline){
        let n=a.children.len()
        let cont=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(width:100%,inset:(bottom:5pt),align(right,[续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))]))
        })
        table(columns:t.columns,table.header(cont,table.hline(stroke:1pt),..a.children,table.hline(stroke:.55pt)),..t.children.slice(1),table.hline(stroke:1pt))
      }else{t}
    }
    f
  }
  let run(doc,appendix:false)={
    let num(..n)={
      let a=n.pos()
      if a.len()==1{if appendix{[附录 #numbering("A",a.first())]}else{[第 #a.first() 章]}}
      else if a.len()==2 or a.len()==3{numbering(if appendix{"A.1"}else{"1.1"},..a)}
      else if a.len()==4{[（#a.last()）]}else if a.len()==5{[#a.last()）]}else{str(a.last())}
    }
    set heading(numbering:num)
    let render(items,k)={
      let fig(n)=if k==0{str(n)}else if appendix{numbering("A",k)+str(n)}else{str(k)+"-"+str(n)}
      show figure.where(kind:image):set figure(supplement:[图],numbering:fig)
      show figure.where(kind:table):set figure(supplement:[表],numbering:fig)
      set math.equation(numbering:n=>[(#fig(n))],supplement:[式],number-align:right)
      items.join()
    }
    let k=0
    let pending=()
    for node in (if doc.func()==[].func(){doc.children}else{(doc,)}){
      if node.func()==heading and node.at("depth",default:1)==1 and node.at("outlined",default:true){
        render(pending,k)
        pending=();k+=1
        if k>1 or not appendix{pagebreak(weak:true)}
        if not appendix{header-mark([第 #k 章 #node.body])}
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        node
      }else{pending.push(node)}
    }
    render(pending,k)
  }
  run(slots.body)
  if not blind and "acknowledgements" in slots{special([致　谢],slots.acknowledgements,listed:true)}
  if slots.bibliography not in (none,[],[ ]){
    special([参考文献],render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt,hanging-indent:2em),listed:true)
  }
  if "appendix" in slots{
    special([附　录],{
      counter(heading).update(0)
      run(slots.appendix,appendix:true)
    },listed:true)
  }
}
