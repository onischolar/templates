#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:), slots:(:)) = {
  let meta = if meta.is_blind { meta + (ai_declaration: meta.at("ai_declaration_blind", default: "")) } else { meta }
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
  show: oni-figures.with(translated:(image:[Fig.],table:[Tab.]),layout:p=>{
    if p.above{
      p.captions
      v(4pt)
      p.body
    }else{
      p.body
      p.captions
    }
    if p.note!=none{align(left,text(font:zh-serif,size:9pt,p.note))}
    p.footnotes
  })
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let filled(v)=v not in (none,"",[],[ ],())
  let article-type=meta.at("article_type",default:"药物研究")
  let body-size=if article-type=="临床药师交流园地"{10.5pt}else{14pt}
  let leading=body-size/2
  let side-margin=if article-type=="药品不良反应与不良事件"{20mm}else if article-type in ("药物制剂","循证医学"){25mm}else{31.75mm}
  let authors=if meta.is_blind{()}else{meta.authors}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(a=>a.name).filter(filled).dedup()
  let unit-en(u)=affiliations.find(a=>a.name==u and filled(a.at("name_en",default:none)))
  let author-names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:none)
    let indices=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or unit-en(u)!=none)).dedup().map(u=>str(units.position(v=>v==u)+1))
    if filled(n){[#n#if units.len()>1 and indices.len()>0{super(indices.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(filled).join(if en{", "}else{"，"})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or unit-en(u)!=none).map(((i,u))=>[#if units.len()>1{str(i+1)+". "}#if en{unit-en(u).name_en}else{u}]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:side-margin,y:25.4mm),columns:1,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:body-size,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:leading,spacing:leading,justify:true)
  let line-block(c,size:10.5pt,font:zh-serif,bold:false,a:left,space:5.25pt,sticky:false)=if filled(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:size/2,spacing:size/2,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  line-block(meta.title,size:18pt,font:zh-strong,bold:true,a:center,space:10pt,sticky:true)
  line-block(author-names(),size:14pt,font:zh-kai,a:center,sticky:true)
  if units.len()>0{line-block([（#addresses()）],size:if article-type=="临床药师交流园地"{9pt}else{14pt},font:zh-serif,a:center)}
  if filled(slot("abstract")){line-block([#text(font:zh-strong,weight:"bold")[摘　要　]#slot("abstract")],size:10.5pt)}
  if meta.keywords_list.len()>0{line-block([#text(font:zh-strong,weight:"bold")[关键词　]#meta.keywords_list.join("；")],size:10.5pt)}
  let codes=()
  if filled(field("clc")){codes.push([中图分类号：#field("clc")])}
  if filled(field("document_code")){codes.push([文献标识码：#field("document_code")])}
  if filled(field("article_number")){codes.push([文章编号：#field("article_number")])}
  if codes.len()>0{line-block(codes.join(h(1em)),size:9pt)}
  if filled(field("doi")){line-block([DOI：#field("doi")],size:9pt)}
  line-block(field("title_en"),size:18pt,font:latin-serif,bold:true,a:center,space:10pt,sticky:true)
  line-block(author-names(en:true),size:12pt,font:latin-serif,a:center,sticky:true)
  if units.any(u=>unit-en(u)!=none){line-block(emph([(#addresses(en:true))]),font:latin-serif,size:10.5pt,a:center)}
  if filled(slot("abstract-en")){line-block([#strong[ABSTRACT　]#slot("abstract-en")],font:latin-serif,size:10.5pt)}
  if meta.keywords_en_list.len()>0{line-block([#strong[KEY WORDS　]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
  set heading(numbering:"1.1",supplement:[节])
  show heading:set text(font:zh-serif,size:body-size,weight:"regular")
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:1):set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:false)
  show heading.where(level:1):set block(sticky:true,above:leading,below:leading)
  show heading.where(level:2):it=>context{
    set text(font:zh-kai,size:14pt)
    [#if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))}#h(.5em)#it.body#h(.5em)]
  }
  show heading.where(level:3):it=>context[
    #if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))}#h(.5em)#it.body#h(.5em)
  ]
  show heading.where(level:4):it=>context[
    #if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))}#h(.5em)#it.body#h(.5em)
  ]
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set block(sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top,inset:(x:3pt,top:3pt,bottom:6pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  oni-run-in-headings(slot("body"),levels:(2,3,4))
  if filled(slot("appendix")){render-appendix(oni-run-in-headings(slot("appendix"),levels:(2,3,4)))}
  if not meta.is_blind and filled(slot("acknowledgements")){line-block([#strong[致谢　]#slot("acknowledgements")])}
  if filled(field("ethics")){line-block([#strong[伦理声明　]#field("ethics")])}
  if filled(field("conflict")){line-block([#strong[利益冲突　]#field("conflict")])}
  if filled(field("ai_declaration")){line-block([#strong[AI使用声明　]#field("ai_declaration")])}
  if filled(slot("bibliography")) or filled(slot("bib_manual")){
    line-block([参考文献],font:zh-strong,bold:true,a:center,space:7pt,sticky:true)
    {
      set text(size:10.5pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      let manual=slots.at("bib_manual",default:none)
      if manual!=none{manual}
      oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:4pt)
    }
  }
  if not meta.is_blind{
    if filled(field("author_bio")){line-block([#strong[作者简介　]#field("author_bio")])}
    if filled(field("correspondence")){line-block([#strong[通信作者　]#field("correspondence")])}
    if filled(field("co_first_author")){line-block([#strong[共同第一作者　]#field("co_first_author")])}
    if filled(field("funding")){line-block([#strong[基金项目　]#field("funding")])}
  }
}
