#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let part=g("document_part",d:"manuscript")
  let type=g("article_type",d:"papers")
  let practice=type=="practices"
  let named=not meta.is_blind and part in ("manuscript","title","review-copy")
  let people=if named{meta.authors}else{()}
  let zh=meta.lang_code=="zh"
  let tr(en,cn)=if zh{cn}else{en}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:if zh{zh-serif}else{latin-serif},size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:if zh{2em}else{.5in},all:true),justify:false,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:18pt,below:8.7pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure:set block(above:9pt,below:9pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)")
  let note-counter=counter("laf-endnotes")
  show footnote:f=>{
    note-counter.step()
    context {let n=note-counter.get().first();[#super(str(n))#metadata((n:n,body:f.body))<laf-note>]}
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt)
  show footnote.entry:none
  let endnotes()=context{
    let rows=query(<laf-note>).map(r=>r.value)
    if rows.len()>0 or present("endnotes"){
      heading(numbering:none,tr([Notes],[注释]))
      for r in rows{block(width:100%,[#r.n. #r.body])}
      if present("endnotes"){s("endnotes");parbreak()}
    }
  }
  let find-notes(c)={
    if c==none{return ()}
    if c.func()==footnote{return (c,)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(find-notes).flatten()
  }
  let table-body(body)={
    let rows=find-notes(body)
    counter("laf-table-note").update(0)
    {
      show footnote:f=>{
        counter("laf-table-note").step()
        context super(numbering("a",counter("laf-table-note").get().first()))
      }
      body
    }
    for (i,n) in rows.enumerate(){align(left,block(width:100%,above:3pt,[#super(numbering("a",i+1)) #n.body]))}
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(5pt,weak:true)}
      table-body(p.body)
      if not p.above{v(5pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:3pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(size:10pt,style:"italic",t))
  let title()=if has(meta.title){block(width:100%,below:10pt,sticky:true,align(center,text(size:15pt,weight:"bold",meta.title)))}
  let identity()=if named{
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:5pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>if zh{u.at("name",default:"")}else{if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}}).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let ca=people.filter(a=>a.at("corresponding",default:false)).first(default:none)
    if ca==none{ca=people.filter(a=>has(a.at("email",default:""))).first(default:none)}
    if people.len()>0{block(people.map(a=>[#a.name#if aff(a).len()>0{super(aff(a).map(u=>str(units.position(v=>v==u)+1)).join(","))}#if ca!=none and a==ca{super("*")}]).join(", "))}
    for (i,u) in units.enumerate(){block([#super(str(i+1)) #u])}
    if ca!=none{
      block([#tr("Corresponding author","通信作者") : #ca.name])
      let address=g("correspondence_address",d:ca.at("address",default:""))
      if has(address){block([#tr("Address","地址"): #address])}
      if has(ca.at("email",default:"")){block([#tr("Email","电子邮件"): #ca.email])}
    }
    section(tr([Contact details],[联系信息]),"contact-details")
    section(tr([Present address],[现址]),"present-address")
  }
  let title-extras()=if named{
    section(tr([Funding],[基金项目]),"funding")
    section(tr([Acknowledgements],[致谢]),"acknowledgements")
  }
  let keys()=if meta.keywords_list.len()>0{block(width:100%,above:6pt,[#strong(if practice{tr([Features:],[特征：])}else{tr([Keywords:],[关键词：])}) #meta.keywords_list.join(tr("; ","；"))])}
  let opening()={
    if not practice{section(tr([Abstract],[摘要]),"abstract")}
    else if present("abstract"){
      if part=="review-copy"{section(tr([Abstract],[摘要]),"abstract")}
      else{notice(tr([The abstract is supplied in the complete manuscript; Pioneering Practices uses practice reflections.],[摘要保留在完整稿中；前沿实践栏目采用实践反思。]))}
    }
    keys()
    if practice{section(tr([Practice reflections],[实践反思]),"practice-reflections")}
  }
  let appendix()=if present("appendix"){
    set heading(numbering:none)
    heading(numbering:none,tr([Appendix],[附录]))
    s("appendix")
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,tr([References],[参考文献]))
    if present("bibliography"){render-bib(s("bibliography"),size:11pt,leading:5pt,entry-spacing:5pt)}else{s("bib_manual")}
  }
  let title-zh()={
    if has(g("title_zh")) or present("abstract-zh"){
      if part=="review-copy"{if has(g("title_zh")){heading(numbering:none)[中文题名];text(font:zh-serif,lang:"zh",g("title_zh"))};section([中文摘要],"abstract-zh")}
      else{notice(tr([The Chinese title page is supplied with the complete bilingual manuscript.],[中文题页内容见完整双语稿。]))}
    }
  }
  let main-body()={s("body");s("figures");s("tables");appendix()}
  let capture(body)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
      pdf.artifact([#metadata((n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},alt:f.at("alt",default:none)))<laf-art>])
    }
    show figure.where(kind:table):none
    show table:t=>none
    show text:none
    show raw:none
    show ref:none
    show line:none
    show heading:none
    show quote:q=>q.body
    show list:none
    show enum:none
    show parbreak:none
    show pagebreak:none
    show math.equation:none
    show footnote:none
    pdf.artifact(body)
  }
  let artwork()=context{
    for (i,r) in query(<laf-art>).map(v=>v.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      {
        set figure(numbering:_=>r.n,alt:if r.alt!=none{r.alt}else{if has(r.title){number-text(r.title)}})
        oni-figure(r.body,kind:image,caption:r.title)
      }
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
    }
  }
  if part=="title"{set page(numbering:none);title();identity();title-extras()}
  else if part=="highlights"{title();section(tr([Highlights],[研究亮点]),"highlights")}
  else if part=="graphical-abstract"{
    set page(width:26cm,height:10cm,margin:5mm,numbering:none)
    show image:set image(width:100%,height:100%,fit:"contain")
    show figure:f=>f.body
    s("graphical-abstract")
  }
  else if part=="supplement"{title();section(tr([Supplementary material],[补充材料]),"supplement");if present("supplement"){refs()}}
  else if part=="figures"{title();capture(main-body());artwork();section(tr([Figure captions],[图题]),"figure-legends")}
  else{
    title()
    if named{identity();if part=="review-copy"{title-extras()}else{if present("funding") or present("acknowledgements"){notice(tr([Funding and acknowledgements are supplied on the separate title page.],[基金项目和致谢在独立题页中提供。]))}}}
    opening()
    main-body()
    if practice and named{section(tr([Project information],[项目信息]),"project-information")}
    else if named and present("project-information"){section(tr([Project information],[项目信息]),"project-information")}
    else if not named{section(tr([Project information],[项目信息]),"project-information-blind")}
    if not practice and present("practice-reflections"){section(tr([Practice reflections],[实践反思]),"practice-reflections")}
    let safe(k)=if named{k}else{k+"-blind"}
    if named{section(tr([Author contributions],[作者贡献]),"author-contributions");section(tr([Conflicts of interest],[利益冲突]),"conflicts")}
    section(tr([Ethics],[伦理声明]),safe("ethics"))
    section(tr([AI disclosure],[人工智能使用声明]),safe("ai-declaration"))
    section(tr([Data availability],[数据可用性]),safe("data-availability"))
    endnotes()
    refs()
    section(tr([Figure captions],[图题]),"figure-legends")
    section(tr([Table captions],[表题]),"table-legends")
    title-zh()
    if part=="review-copy"{
      section(tr([Graphical abstract],[图文摘要]),"graphical-abstract")
      section(tr([Highlights],[研究亮点]),"highlights")
      section(tr([Supplementary material],[补充材料]),"supplement")
    }else{
      if present("graphical-abstract"){notice(tr([The graphical abstract is supplied as a separate file.],[图文摘要另行提供。]))}
      if present("highlights"){notice(tr([Highlights are supplied as a separate file.],[研究亮点另行提供。]))}
      if present("supplement"){notice(tr([Supplementary material is supplied as a separate file.],[补充材料另行提供。]))}
    }
  }
}
