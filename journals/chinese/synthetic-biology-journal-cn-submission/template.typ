#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:), slots:(:)) = {
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  show: oni-caption-en-above
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let filled(v)=v not in (none,"",[],[ ],())
  let authors=if meta.is_blind{()}else{meta.authors}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(a=>a.name).filter(filled).dedup()
  let unit-en(u)=affiliations.find(a=>a.name==u and filled(a.at("name_en",default:none)))
  let author-names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:none)
    let indices=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or unit-en(u)!=none)).dedup().map(u=>str(units.position(v=>v==u)+1))
    if filled(n){[#n#if indices.len()>0{super(indices.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(filled).join(if en{", "}else{"，"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  let article=meta.at("article_type",default:"研究论文")
  set page(width:595.35pt,height:807.95pt,margin:(top:82.2pt,bottom:73.7pt,x:56.7pt),footer:context align(right,[#counter(page).display("1") / #counter(page).final().first()]))
  set par.line(numbering:n=>text(font:latin-serif,size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt)
  show footnote.entry:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show raw:set par.line(numbering:none)
  set text(font:zh-serif,size:11pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  let line(c,size:10.5pt,font:zh-serif,bold:false,a:left,space:5pt,sticky:false)=if filled(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  let front={
    line(article,size:18pt,font:zh-strong,bold:true,a:left,space:8pt,sticky:true)
    if filled(field("doi")){line([DOI: #field("doi")],size:9pt,a:left)}
    line(meta.title,size:19pt,font:zh-strong,bold:true,a:left,space:17.85pt,sticky:true)
    line(author-names(),font:zh-fangsong,size:11pt,a:left,sticky:true)
    if units.len()>0 {
      for (i,u) in units.enumerate(){line([#str(i+1) #u],font:zh-fangsong,size:9pt,a:left,space:2pt,sticky:true)}
    }
    if article!="序" and filled(slot("abstract")){line([#text(font:zh-strong,weight:"bold")[摘要：]#slot("abstract")],font:zh-sans,size:10pt)}
    if article!="序" and meta.keywords_list.len()>0 {line([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:9pt)}
    if filled(field("clc")){line([中图分类号：#field("clc")],size:9pt)}
    if filled(field("document_code")){line([文献标志码：#field("document_code")],size:9pt)}
    if filled(field("title_en")){line(field("title_en"),font:latin-serif,size:16pt,bold:true,a:center,space:21pt,sticky:true)}
    line(author-names(en:true),font:latin-serif,size:10.5pt,a:center,sticky:true)
    for (i,u) in units.enumerate().filter(((i,u))=>unit-en(u)!=none){line([#str(i+1) #unit-en(u).name_en],font:latin-serif,size:9pt,a:center,space:2pt,sticky:true)}
    if article!="序" and filled(slot("abstract-en")){line([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif,size:9pt)}
    if article!="序" and filled(slot("graphical-abstract")){
      block(width:100%,{
        set figure(numbering:none,supplement:none)
        align(center,slot("graphical-abstract"))
      })
    }
    if article!="序" and meta.keywords_en_list.len()>0{line([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
  }
  front
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let notes=()
  if not meta.is_blind {
    if filled(field("funding")){notes.push([基金项目：#field("funding")])}
  }
  if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()));counter(footnote).update(0)}
  set heading(numbering:"1.1",supplement:[节])
  show heading:set block(sticky:true,above:5pt,below:5pt)
  show heading:set text(font:zh-kai,size:11pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-serif,size:13pt,weight:"bold")
  show heading.where(level:1):set block(above:23.65pt,below:15.75pt)
  show heading.where(level:2):set text(font:zh-strong,size:10pt,weight:"bold")
  show heading.where(level:2):set block(above:15.75pt,below:11.55pt)
  show heading:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top,inset:(x:3pt,top:3pt,bottom:6pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  if article in ("数据库论文","数据集论文") and filled(slot("database-profile")){slot("database-profile")}
  if article not in ("数据库论文","数据集论文") and filled(slot("database-profile")){
    line([已填数据库信息，当前稿件类型不排该栏；请切换数据库论文或数据集论文类型。])
  }
  slot("body")
  if filled(slot("symbols")){line([符号说明],bold:true,sticky:true);slot("symbols")}
  if filled(slot("bibliography")) or filled(slot("bib_manual")){
    line([参考文献],font:zh-strong,bold:true,a:center,sticky:true)
    block({
      set text(size:8pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      let manual=slots.at("bib_manual",default:none)
      if manual!=none{manual}
      oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:4pt)
    })
  }
  if not meta.is_blind {
    if filled(field("correspondence")){line([通信作者简介：#field("correspondence")])}
    if filled(field("author_bio")){line([第一作者简介：#field("author_bio")])}
    if filled(slot("biography")){slot("biography")}
    if filled(field("author_contribution")){line([#strong[作者贡献声明：]#field("author_contribution")])}
    if filled(slot("acknowledgements")){line([#strong[致谢：]#slot("acknowledgements")])}
    if filled(field("ethics")){line([#strong[科研伦理：]#field("ethics")])}
    if filled(field("conflict")){line([#strong[利益冲突：]#field("conflict")])}
    if filled(field("data_availability")){line([#strong[数据可用性：]#field("data_availability")])}
  }
  if filled(field("data_citation")){line([#strong[数据引用：]#field("data_citation")])}
  if filled(slot("appendix")){
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"1")
    show: oni-figures.with(translated:(image:[Supplementary Fig. S],table:[Supplementary Table S]))
    show figure.where(kind:image):set figure(supplement:[附图])
    show figure.where(kind:table):set figure(supplement:[附表])
    render-appendix(slot("appendix"))
  }
}
