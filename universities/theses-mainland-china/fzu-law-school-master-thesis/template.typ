#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib,oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let academic=meta.at("degree",default:"academic")!="professional"
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let cw=(..latin-serif,..zh-serif)
  let head=(..latin-serif,..zh-sans)
  let subtitle=g("subtitle")
  let school=[福州大学]
  let caption=if academic{[福州大学硕士学位论文]}else{[福州大学法律硕士学位论文]}
  set document(title:meta.title,author:names)
  set text(font:cw,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  if not blind and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"))}
  else{
    page(paper:"a4",margin:1in,header:none,footer:none,{
      set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
      let val(k)=if blind{""}else{g(k)}
      let side(t,v)=[#t #underline(v)]
      grid(columns:(1fr,150pt,1fr),column-gutter:4pt,
        text(size:10pt,[#side([分类号：],g("classification")) #side([收藏编号：],g("archive_no")) 学校代码：10386]),
        if not blind{image("university.png",alt:"福州大学校徽及校名",width:150pt)}else{align(center,text(school,font:head,size:22pt))},
        text(size:10pt,[#side([学号：],val("student_id")) #side([编号：],val("thesis_no"))]))
      if academic{
        if not blind{align(center,image("academic.png",alt:"学术型硕士研究生学位（毕业）论文",width:385pt))}
        else{align(center,text([学术型硕士研究生学位（毕业）论文],font:zh-kai,size:19pt))}
      }else{
        if not blind{align(center,image("professional.png",alt:"法律硕士专业学位研究生学位（毕业）论文",width:402pt))}
        else{align(center,text([法律硕士专业学位研究生学位（毕业）论文],font:zh-kai,size:19pt))}
        if g("research_type")!=""{block(above:6pt,align(center,text([（#g("research_type")）],font:zh-kai,size:14pt)))}
      }
      v(34pt)
      block(inset:(x:12pt),align(center,text(underline(meta.title),font:zh-kai,size:22pt,weight:"bold")))
      if subtitle!=""{block(above:7pt,align(right,text([——#subtitle],font:head,size:14pt,weight:"bold")))}
      v(39pt)
      let f(t,v)=if v!=""{block(above:7pt,below:3pt,grid(columns:(9em,1fr),t,block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),v)))}
      block(width:100%,inset:(x:31pt),text(size:14pt,weight:"bold",{
        if academic{f([学科专业：],g("discipline"))}
        f([研究方向：],g("research"))
        if not blind{
          f([研究生姓名：],names.join("、"));f([指导教师、职称：],g("supervisor"));f([协助导师、职称：],g("assistant_supervisor"))
          f([所在学院：],g("college"));f([答辩委员会主席：],g("chair"))
        }
      }))
      if g("date")!=""{v(22pt);align(center,g("date"))}
    })
  }
  if not blind{
    if g("statement_pdf")!=""{
      oni-embed-pdf-pages(g("statement_pdf"))
      if g("statement_pdf_second")!=""{oni-embed-pdf-pages(g("statement_pdf_second"))}
    }
    else if "declaration" in slots{
      page(paper:"a4",margin:1in,header:none,footer:none,slots.declaration)
    }
  }
  set page(paper:"a4",margin:1in,header:none,footer:none)
  let hdr=heading.where(level:1)
  show heading:set text(font:head,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show hdr:set text(size:16pt)
  show hdr:set align(center)
  show hdr:set block(above:20pt,below:20pt,sticky:true)
  let start(t,c,listed:false)={pagebreak(weak:true);heading(t,numbering:none,outlined:listed);c}
  let kw(t,words,font:head)=if words.len()>0{block(above:8pt,below:8pt,text([#t#words.join("，")],font:font,weight:"bold"))}
  if "abstract" in slots{
    start([内容摘要],{slots.abstract;kw([关键词：],meta.keywords_list)})
  }
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    set par(first-line-indent:0pt)
    show heading:set text(font:latin-serif)
    start([Abstract],{slots.at("abstract-en");kw([Key words: ],meta.keywords_en_list,font:latin-serif)})
  }
  show outline.entry:set text(size:12pt,font:cw)
  show outline.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  start([目录],outline(title:none,depth:if academic{4}else{3},indent:0pt))
  pagebreak(weak:true)
  let header=context align(center,text(if calc.odd(counter(page).get().first()){meta.title}else{caption},font:cw,size:10.5pt))
  set page(header:header,footer:context align(center,text(counter(page).display("1"),font:latin-serif,size:10.5pt)))
  counter(page).update(1)
  show footnote.entry:set text(font:cw,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:x=>context{
    let q=x.note.location()
    block(breakable:false,[#link(q,numbering(x.note.numbering, ..counter(footnote).at(x.note.location())))#h(.6em)#x.note.body])
  }
  let flatten(x)={
    if x.func()==footnote{flatten(x.body)}
    else if x.func()==[].func(){x.children.map(flatten).join()}
    else if x.func()==par{par(flatten(x.body))}
    else{x}
  }
  let normalize(x)={
    if x.func()==footnote{footnote(flatten(x.body))}
    else if x.func()==[].func(){x.children.map(normalize).join()}
    else if x.func()==par{par(normalize(x.body))}
    else{x}
  }
  show figure.caption:set text(size:10.5pt,font:cw)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  let render-body(doc)={
    let hnum(..n)={
      let a=n.pos();let k=a.last();let l=a.len()
      if academic and l==1{[第#numbering("一",k)章]}
      else{
        let j=l - (if academic{1}else{0})
        if j==1{[#numbering("一",k)、]}else if j==2{[（#numbering("一",k)）]}
        else if j==3{[#k.]}else{[（#k）]}
      }
    }
    set heading(numbering:hnum)
    if academic{
      show hdr:set text(size:18pt)
      show hdr:set block(above:30pt,below:30pt,sticky:true)
      show heading.where(level:2):set align(center)
      show heading.where(level:2):set text(size:16pt)
      show heading.where(level:2):set block(above:20pt,below:20pt,sticky:true)
    }
    let minor=if academic{3}else{2}
    show heading.where(level:minor):set text(size:15pt)
    show heading.where(level:minor):set block(above:9pt,below:9pt,sticky:true)
    show heading.where(level:minor + 1):set text(size:12pt)
    show heading.where(level:minor + 1):set block(above:7.5pt,below:7.5pt,sticky:true)
    show heading.where(level:minor + 2):set text(font:cw,size:12pt,weight:"regular")
    show heading.where(level:minor):set pad(left:2em)
    show heading.where(level:minor + 1):set pad(left:2em)
    show heading.where(level:minor + 2):set pad(left:2em)
    for node in (if doc.func()==[].func(){doc.children}else{(doc,)}){
      if node.func()==heading and node.at("depth",default:1)==1{
        pagebreak(weak:true)
        if node.body in ([绪论],[引言],[引论],[结论],[结语]){preserve-heading(node,heading(node.body,numbering:none))}else{node}
      }else{normalize(node)}
    }
  }
  render-body(slots.body)
  if slots.bib_entries.len()>0{
    let entries=slots.bib_entries.sorted(key:e=>e.at("order",default:e.index))
    let group(e)=if e.lang!="zh"{5}
      else if e.type in ("book","chapter","collection"){0}
      else if e.type in ("article-journal","article-magazine","article-newspaper","paper-conference","thesis"){1}
      else if e.type in ("entry-dictionary","entry-encyclopedia"){2}
      else if e.type in ("legislation","bill","regulation"){3}
      else{4}
    let bucket=([著作类],[论文类],[辞书类],[法规类],[资料类],[外文类])
    let formatted(entries)=for (i,e) in entries.enumerate(){
      block(breakable:false,above:0pt,below:7pt,render-bib(
        oni-bib-default(mode:"hanging",entries:(e+(label:[[#(i + 1)]]),)),
        size:10.5pt,leading:7pt,entry-spacing:7pt,hanging-indent:0pt))
    }
    start([参考文献],{
      render-bib(slots.at("bib_manual", default: none),size:10.5pt,leading:7pt,entry-spacing:7pt)
      if slots.bib_entries.any(e=>e.label!=none){
        render-bib(oni-bib-default(mode:"hanging",entries:slots.bib_entries),size:10.5pt,leading:7pt,entry-spacing:7pt,hanging-indent:0pt)
      }else if g("compact_references")==true{formatted(entries.sorted(key:group))}
      else{
        let idx=0
        for (g,t) in bucket.enumerate(){
          let subset=entries.filter(e=>group(e)==g)
          if subset.len()>0{idx+=1;block(above:7.5pt,below:0pt,sticky:true,text([#numbering("一",idx)、#t],font:head,size:12pt));formatted(subset)}
        }
      }
    },listed:true)
  }else if slots.bibliography not in (none,[]){start([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:7pt,entry-spacing:7pt),listed:true)}
  if not blind and "acknowledgements" in slots{start([谢辞],slots.acknowledgements,listed:true)}
  if "appendix" in slots{start([附录],normalize(slots.appendix),listed:true)}
  if not blind and "publications" in slots{start([攻读硕士学位期间的研究成果],slots.publications,listed:true)}
}
