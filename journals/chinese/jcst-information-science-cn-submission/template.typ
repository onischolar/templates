#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let main=zh-serif+latin-serif
  let hei=zh-sans+latin-serif
  let kai=zh-kai+latin-serif
  let title=meta.title
  let volume=g("volume")
  let issue=g("issue")
  let date=g("issue_date")
  let short=if g("short_title")!=""{g("short_title")}else{title.clusters().slice(0,calc.min(24,title.clusters().len())).join()}
  let centered(c,size:10pt,font:main,weight:"regular")=align(center,block({set par(first-line-indent:0pt);text(c,size:size,font:font,weight:weight)}))
  let first=authors.at(0,default:(:)).at("name",default:"")
  let head=context{
    set text(font:main,size:8pt)
    set par(first-line-indent:0pt)
    let n=counter(page).get().first()
    if n==1{
      [情报学报#if date!=""{[　#date]}#if volume!=""{[　第#volume 卷]}#if issue!=""{[　第#issue 期]}]
      linebreak()
      let issue-ref=(
        if g("issue_date_en")!=""{g("issue_date_en")},
        if volume!="" or issue!=""{[#volume#if issue!=""{[(#issue)]}]},
      ).filter(v=>v!=none)
      [Journal of the China Society for Scientific and Technical Information#if issue-ref.len()>0{[, #issue-ref.join([, ])]}#if g("article_pages")!=""{[: #g("article_pages")]}]
    }else{
      let odd=calc.odd(n)
      grid(columns:(22mm,1fr,22mm),
        if odd and issue!=""{[第#issue 期]}else if not odd{str(n)}else{[]},
        align(center,if odd{[#if first!=""{first;if authors.len()>1{[等]};[：]}#short]}else{[情　报　学　报]}),
        align(right,if odd{str(n)}else if volume!=""{[第#volume 卷]}else{[]}))
      line(length:100%,stroke:.4pt)
    }
  }
  set page(width:210mm,height:286mm,margin:(left:19mm,right:19mm,top:26mm,bottom:20mm),header:head,header-ascent:11mm,numbering:none)
  set document(title:title,author:authors.map(a=>a.name))
  set text(font:main,size:10pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:21pt,all:true),leading:4pt,spacing:4pt)
  let people(en:false)={
    let key=if en{"name_en"}else{"name"}
    let aff=if en{"affiliation_en"}else{"affiliation"}
    let who=authors.filter(a=>a.at(key,default:"")!="")
    let addresses=who.map(a=>a.at("affiliation_list",default:()).map(u=>if en{let n=u.at("name_en",default:"");if n in (none,""){u.name}else{n}}else{u.name})).flatten().dedup()
    if who.len()>0{
      centered(who.map(a=>a.at(key)).join(if en{", "}else{"　"}),size:if en{11pt}else{14pt},font:if en{latin-serif}else{kai})
    }
    if addresses.len()>0{
      v(4pt)
      centered([( #addresses.join(if en{"; "}else{"；"}) )],size:9pt,font:if en{latin-serif}else{main})
    }
  }
  let fields(label,contents,en:false)=block(inset:(x:if en{20pt}else{14pt}),{
    set par(first-line-indent:0pt)
    set text(font:if en{latin-serif}else{main},size:9pt)
    [#text(label,font:if en{latin-serif}else{hei},size:if en{9pt}else{9.5pt},weight:if en{"bold"}else{"regular"})#contents]
  })
  v(22pt)
  centered(title,size:22pt,font:hei)
  let dategroup=(
    if g("received")!=""{[收稿日期：#g("received")]},
    if g("revised")!=""{[修回日期：#g("revised")]},
  ).filter(c=>c!=none)
  let bio=(
    if dategroup.len()>0{dategroup.join([；])},
    if not blind and g("funding")!=""{[基金项目：#g("funding")]},
    if not blind and g("author_bio")!=""{[作者简介：#g("author_bio")]},
  ).filter(c=>c!=none and c!=[])
  set footnote(numbering:"(1)")
  show footnote.entry: set par(first-line-indent:0pt,leading:3pt)
  show footnote.entry: set text(size:8pt)
  if bio.len()>0{footnote(numbering:n=>none,bio.join(linebreak()));counter(footnote).update(0)}
  v(10pt);people();v(10pt)
  if "abstract" in slots{fields([摘　要　],slots.abstract)}
  if meta.keywords_list.len()>0{fields([关键词　],meta.keywords_list.join("；"))}
  {
    set text(lang:"en",font:latin-serif)
    if g("title_en")!=""{v(16pt);centered(g("title_en"),size:16pt,font:latin-serif,weight:"bold");v(4pt)}
    people(en:true)
    if "abstract-en" in slots{fields([Abstract: ],slots.at("abstract-en"),en:true)}
    if meta.keywords_en_list.len()>0{fields([Key words: ],meta.keywords_en_list.join("; "),en:true)}
  }
  set heading(numbering:"1.1.1")
  show heading:set par(first-line-indent:0pt)
  show heading:it=>{
    let level=it.depth
    set text(font:if level < 3{hei}else{kai},size:(13pt,11pt,10.5pt).at(level - 1,default:10pt),weight:if level < 3{"bold"}else{"regular"})
    block(above:if level==1{10pt}else{7pt},below:if level==1{10pt}else{5pt},sticky:true,it)
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption:set text(size:9pt)
  show figure.where(kind:table):set text(font:main,size:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):it=>{
    show figure.caption:set text(font:hei,size:9pt,weight:"bold")
    it
  }
  set math.equation(numbering:"(1)",number-align:end)
  v(8pt);slots.body
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if "appendix" in slots{ render-appendix(slots.appendix) }
  if not blind and "acknowledgements" in slots{heading(numbering:none)[致谢];slots.acknowledgements}
  if slots.bibliography!=none{
    v(5pt);centered([参　考　文　献],size:11pt,font:hei)
    render-bib(slots.bibliography,size:8pt,leading:3pt,entry-spacing:3pt)
  }
  if not blind and g("editor")!=""{align(right,text(font:kai,[（责任编辑　#g("editor")）]))}
}
