#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  let meta = {
    let out = meta
    if meta.is_blind {
      for (key, safe) in (("ethics","anonymous_ethics"),) { out.insert(key, meta.at(safe, default: "")) }
    }
    out
  }
  show: oni-academic-defaults
  show: oni-caption-en-above
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let filled(v)=v not in (none,"",[],[ ],())
  let authors=if meta.is_blind{()}else{meta.authors}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(a=>a.name).filter(filled).dedup()
  let english-unit(u)=affiliations.find(a=>a.name==u and filled(a.at("name_en",default:none)))
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:none)
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or english-unit(u)!=none)).dedup().map(u=>str(units.position(x=>u==x)+1))
    if filled(name){[#name#if ids.len()>0 and units.len()>1{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(filled).join(if en{", "}else{h(1em)})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or english-unit(u)!=none).map(((i,u))=>[#if units.len()>1{str(i+1)+". "}#if en{english-unit(u).name_en}else{u}]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:calc.max(0pt,(210mm-35*12pt)/2),top:26mm,bottom:26mm),columns:1,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:12pt,spacing:12pt,justify:true)
  let line(c,size:12pt,font:zh-serif,bold:false,a:left,space:12pt,sticky:false)=if filled(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:24pt-size,spacing:24pt-size,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  show footnote.entry:set text(size:10.5pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let notes=()
  if not meta.is_blind{
    if filled(field("funding")){notes.push([基金项目：#field("funding")])}
    if filled(field("correspondence")){notes.push([通信作者：#field("correspondence")])}
  }
  if notes.len()>0{
    footnote(numbering:_=>[],notes.join(linebreak()))
    counter(footnote).update(0)
  }
  line(meta.title,font:zh-strong,bold:true,a:center,size:18pt,sticky:true)
  line(names(),a:center,sticky:true)
  line(addresses(),a:center,size:10.5pt,sticky:true)
  if filled(slot("abstract")){line([#strong[【摘要】]#slot("abstract")])}
  if meta.keywords_list.len()>0{line([#strong[【关键词】]#meta.keywords_list.join("；")])}
  if filled(field("title_en")){line(field("title_en"),size:14pt,font:latin-serif,bold:true,sticky:true)}
  line(names(en:true),font:latin-serif,sticky:true)
  line(addresses(en:true),font:latin-serif,size:11pt,sticky:true)
  if filled(slot("abstract-en")){line([#strong[【Abstract】 ]#slot("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{line([#strong[【Key words】 ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  set heading(numbering:"1.1",supplement:[节])
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:false)
  show heading:set block(sticky:true,above:12pt,below:12pt)
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt,font:zh-serif)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top,inset:(x:3pt,top:3pt,bottom:6pt))
  show table.cell:set text(size:10.5pt,font:zh-serif)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  slot("body")
  if filled(field("ethics")){line([伦理与知情同意：#field("ethics")])}
  if not meta.is_blind and filled(slot("acknowledgements")){line([#strong[致谢：]#slot("acknowledgements")])}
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
  if filled(slot("appendix")){ render-appendix(slot("appendix")) }
  if filled(slot("bibliography")) or filled(slot("bib_manual")){
    line([参考文献],font:zh-strong,bold:true,a:center,sticky:true)
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    let manual=slots.at("bib_manual",default:none)
    if manual!=none{manual}
    oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:5pt)
  }
}
