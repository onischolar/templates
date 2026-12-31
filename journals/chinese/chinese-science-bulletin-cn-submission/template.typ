#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let meta = if meta.is_blind { meta + (ai_disclosure: meta.at("ai_disclosure_blind", default: "")) } else { meta }
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let records=authors.map(a=>a.affiliation_list).flatten()
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],())
  let units=records.map(x=>x.name).filter(has).dedup()
  let sz=10pt
  let pitch=17.25pt
  let lead=pitch - sz
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:53.85pt,top:85.05pt,bottom:51.05pt),numbering:"1")
  set text(font:zh-serif,size:sz,lang:"zh",top-edge:sz,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set par.line(numbering:if g("line_numbers")!=false{"1"}else{none},number-clearance:8pt)
  show raw:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  let row(c,size:sz,p:pitch,font:zh-serif,weight:"regular",style:"normal",pos:left,
      above:0pt,below:0pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,style:style,top-edge:size,bottom-edge:0pt)
      let ld=calc.max(2pt,p - size)
      set par(first-line-indent:0pt,leading:ld,spacing:ld,justify:pos==left)
      align(pos,c)
    })
  }
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>{
    let name=if en{a.name_en}else{a.name}
    let ids=a.affiliation_list.map(u=>units.position(n=>n==u.name)).filter(i=>i!=none).dedup()
    let corresponding=a.at("corresponding",default:false) or a.at("is_corresponding",default:false)
    let equal=a.at("equal_contribution",default:false)
    [#name#if ids.len()>0{super(ids.map(i=>str(i+1)).join(","))}#if corresponding{super(text("*"))}#if equal{super[†]}]
  }).join(if en{[, ]}else{[，]})
  let address(en:false)=units.enumerate().map(((i,n))=>{
    let rec=records.find(x=>x.name==n and has(x.at("name_en",default:"")))
    let txt=if not en{n}else if rec!=none{rec.name_en}else{""}
    if has(txt){[#(i+1). #txt]}
  }).filter(has).join(linebreak())
  let contacts=authors.filter(a=>a.at("corresponding",default:false) or a.at("is_corresponding",default:false))
    .map(a=>a.at("email",default:"")).filter(has).dedup().join("; ")
  row(meta.title,size:20pt,p:26pt,font:zh-serif,weight:"bold",below:10pt,sticky:true)
  if authors.len()>0{
    row(names(),size:12pt,p:16pt,font:zh-kai,below:6pt)
    if has(address()){row(address(),size:8pt,p:12.4pt,below:3pt)}
    if has(g("corresponding_author")){row([\* 联系人：#g("corresponding_author")],size:8pt,p:12.4pt)}
    else if has(contacts){row([\* 联系人，E-mail: #contacts],size:8pt,p:12.4pt)}
    if has(g("equal_contribution")){row([† 同等贡献：#g("equal_contribution")])}
    let dates=(if has(g("received")){[#g("received") 收稿]},
      if has(g("revised")){[#g("revised") 修回]},
      if has(g("accepted")){[#g("accepted") 接受]},
      if has(g("online")){[#g("online") 网络版发表]}).filter(has)
    if dates.len()>0{row(dates.join([，]),size:8pt,p:12.4pt,above:8pt)}
    if has(g("funding")){row(g("funding"),size:8pt,p:12.4pt)}
  }
  if has(s("abstract")){row([#strong[摘要]　#s("abstract")],above:pitch/2)}
  if meta.keywords_list.len()>0{row([#strong[关键词]　#meta.keywords_list.join("；")],below:pitch)}
  set heading(numbering:"1.1")
  // Introductory text has no printed heading in the official submission rules.
  show heading.where(level:1):it=>if it.body in ([引言],[绪论],[Introduction]){
    counter(heading).update(0)
    set par.line(numbering:none)
    none
  }else{it}
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-serif,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:8pt,below:4pt,sticky:true)
  set figure(numbering:"1",gap:5pt)
  show figure:set block(above:pitch,below:pitch)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:8.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  // The bilingual table titles in the official Word sample precede the table.
  show figure.where(kind:table):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    let t=parts.first()
    if f.caption==none or t.func()!=table{f}else{
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let rest=parts.slice(1).join()
      let translated={
        show block.where(above:.35em):x=>if x.body.func()!=align{
          block(width:100%,align(left,text(font:latin-serif,size:8pt)[Table #no #x.body]))
        }
        rest
      }
      let notes={
        show block.where(above:.35em):x=>if x.body.func()==align{x}
        rest
      }
      block(width:100%,sticky:true,{f.caption;translated})
      align(center,t)
      notes
    }
  }
  set table(align:left+top,inset:(x:2pt,y:2pt))
  show table:set text(size:sz)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  set footnote(numbering:"1")
  set footnote.entry(clearance:12pt,gap:4pt)
  show footnote.entry:set text(size:sz)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  s("body")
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
  if has(s("appendix")){ render-appendix(s("appendix")) }
  if named and has(s("acknowledgements")){row([#strong[致谢]　#s("acknowledgements")],above:pitch/2)}
  if named and has(g("author_contributions")){row([#strong[作者贡献]　#g("author_contributions")])}
  if named and has(g("conflict")){row([#strong[利益冲突]　#g("conflict")])}
  if has(g("ai_disclosure")){row([#strong[AI使用声明]　#g("ai_disclosure")])}
  if has(s("bibliography")){
    row([参考文献],size:10.5pt,weight:"bold",above:pitch,below:5pt,sticky:true)
    if has(g("reference_entries")) and slots.bib_entries.len()>0{
      let manual=slots.at("bib_manual",default:none)
      if has(manual){render-bib(manual,size:8pt,leading:4.5pt)}
      let entries=g("reference_entries").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and has(x.last()))
      set text(size:8pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
      for e in slots.bib_entries{
        let edit=entries.find(x=>x.first()==e.key)
        let body=if edit==none{e.body}else{text(edit.last())}
        [#block(width:100%,grid(columns:(18pt,1fr),align:left+top,
           if e.label==none{str(e.index)}else{e.label},body))#if e.target!=none{label(e.target)}]
      }
    }else{render-bib(s("bibliography"),size:8pt,leading:4.5pt,hanging-indent:18pt)}
  }
  if has(g("supplementary")){row([#strong[补充材料]　#g("supplementary")],above:pitch)}
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    pagebreak(weak:true)
    if has(g("title_en")){row(g("title_en"),size:16pt,p:22pt,font:latin-serif,weight:"bold",below:pitch/2,sticky:true)}
    if authors.len()>0 and has(names(en:true)){row(names(en:true),size:12pt,p:16pt,font:latin-serif,below:3pt)}
    if authors.len()>0 and has(address(en:true)){row(address(en:true),size:8pt,p:12.4pt,font:latin-serif,style:"italic",below:3pt)}
    if named and has(contacts){row([\* Corresponding author, E-mail: #contacts],font:latin-serif)}
    if has(s("abstract-en")){row([#strong[Summary]　#s("abstract-en")],font:latin-serif,above:pitch/2)}
    if meta.keywords_en_list.len()>0{row(meta.keywords_en_list.join("; "),font:latin-serif,weight:"bold",above:pitch/2)}
  }
}
