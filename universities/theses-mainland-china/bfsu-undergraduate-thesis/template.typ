#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let cn=meta.lang_code=="zh"
  let rtl-body=meta.lang_code=="ar"
  let g(k)=meta.at(k,default:"")
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let foreign=if cn{g("title_en")}else{meta.title}
  let margin=(x:25.4mm,y:25.4mm)
  let face=latin-serif+zh-serif
  let new()=pagebreak(weak:true)
  let leaf(c)=page(paper:"a4",margin:margin,numbering:none,header:none,footer:none,c)
  let cen(c,n:16pt,dir:ltr)=align(center,{
    set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
    text([#c],size:n,font:face,weight:"bold",dir:dir)
  })
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let kw(t,x,lang)=if x.len()>0{v(12pt);strong(t);x.join(if lang=="zh"{"；"}else{"; "})}
  let ab(t,c,tag,x,lang)={
    new()
    set text(lang:lang,dir:if lang=="ar"{rtl}else{ltr})
    cen(t,dir:if lang=="ar"{rtl}else{ltr});v(12pt);c;kw(tag,x,lang)
  }
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  if not blind and g("cover_pdf")!="" { oni-embed-pdf-pages(g("cover_pdf"),pages:(1,)) }
  if not blind and g("foreign_cover_pdf")!="" { oni-embed-pdf-pages(g("foreign_cover_pdf"),pages:(1,)) } else {leaf({
    let lang=if cn{"en"}else{meta.lang_code}
    set text(lang:lang,dir:if rtl-body{rtl}else{ltr})
    let trans(pair)=if lang=="ar"{pair.last()}else{pair.first()}
    v(1fr);cen(trans(("Beijing Foreign Studies University","جامعة بكين للدراسات الأجنبية")))
    v(1fr)
    cen(if foreign==""{meta.title}else{foreign},n:20pt,dir:if rtl-body{rtl}else{ltr})
    if not blind{
      let rows=((trans(("Author","الطالب")),names.join("、")),(trans(("Student ID","الرقم الجامعي")),g("student_id")),
        (trans(("Department","القسم")),g("department")),(trans(("Program","التخصص")),g("major")),
        (trans(("Supervisor","المشرف")),g("advisor")),(trans(("Date","التاريخ")),g("submitted"))).filter(x=>x.last()!="")
      if rows.len()>0{
        v(1fr)
        align(center,grid(columns:(45mm,82mm),align:(left+top,left+top),column-gutter:4pt,row-gutter:10pt,
          ..rows.map(((a,b))=>(strong(a),[#b])).flatten()))
      }
    }
    v(1fr)
  })}
  if not blind{
    if g("guide_pdf")!=""{oni-embed-pdf-pages(g("guide_pdf"),pages:range(1,calc.max(1,meta.at("guide_pages",default:1))+1))}
    else if "guidance" in slots{leaf(slots.guidance)}
  }
  set heading(numbering:"1.1.1")
  show heading:set text(font:face,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:8pt,sticky:true)
  set page(paper:"a4",margin:margin,numbering:"1")
  counter(page).update(1)
  let content=nodes(slots.body)
  if content.any(x=>x.func()==heading){
    outline(title:cen(if cn{[目　录]}else if rtl-body{[المحتويات]}else{[Contents]}),depth:3,indent:2em)
    new()
  }
  if "abstract" in slots{ab(if not cn and g("title_zh")!=""{[#g("title_zh")#linebreak()摘　要]}else{[摘　要]},slots.abstract,[关键词：],meta.keywords_list,"zh")}
  if "abstract-en" in slots{
    ab(if rtl-body{[الملخص]}else{[Abstract]},slots.at("abstract-en"),
      if rtl-body{[الكلمات المفتاحية:]}else{[Keywords: ]},meta.keywords_en_list,if cn{"en"}else{meta.lang_code})
  }
  new()
  show figure.where(kind:image):set figure(supplement:if cn{[图]}else{[Figure]})
  show figure.where(kind:table):set figure(supplement:if cn{[表]}else{[Table]})
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,justify:false)
  set table(inset:(x:3pt,y:3pt))
  slots.body
  if slots.bibliography!=none and slots.bibliography!=[]{
    new()
    heading(if cn{[参考文献]}else if rtl-body{[المراجع]}else{[References]},numbering:none)
    render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:2pt)
  }
  if not blind and "acknowledgements" in slots{new();heading(if cn{[致谢]}else{[Acknowledgements]},numbering:none);slots.acknowledgements}
  if "appendix" in slots{
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { (if cn{"附录 "}else{"Appendix "}) + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:if cn{[节]}else{[Section]})
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:if cn{[式]}else{[Equation]})
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none,if cn{[附录]}else{[Appendix]})}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
    new();render-appendix(slots.appendix)
  }
  if "abstract-long-zh" in slots{ab([中文长摘要],slots.at("abstract-long-zh"),[],(),"zh")}
  if not blind and g("back_pdf")!=""{oni-embed-pdf-pages(g("back_pdf"),pages:(1,))}
}
