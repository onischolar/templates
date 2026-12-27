#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind=meta.is_blind
  let aa=if blind {()} else {meta.authors}
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",header:none)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt)
  show regex("[!-~]{50,}"): s=>s.text.clusters().chunks(11).map(x=>x.join("")).join(sym.zws)
  let block-text(body,size:10.5pt,font:zh-serif,lang:"zh",indent:0pt,justify:false)={
    set text(size:size,font:font,lang:lang)
    set par(leading:size*.5,spacing:size*.5,first-line-indent:(amount:indent,all:true),justify:justify)
    body
  }
  set heading(numbering:"1.1.1")
  show heading: set par(first-line-indent:0pt,justify:false,leading:5.25pt)
  show heading: set block(above:9pt,below:7pt,sticky:true)
  show heading.where(level:1): set text(font:zh-serif,weight:"regular",size:14pt)
  show heading.where(level:2): set text(font:latin-serif.slice(0,5)+zh-sans,weight:"bold",size:10.5pt)
  show heading.where(level:3): set text(font:latin-serif.slice(0,5)+zh-sans,weight:"bold",size:10.5pt)
  show heading: it=>if it.level > 3 {block(above:5pt,below:4pt,sticky:true,block-text(strong(it.body)))} else {it}
  set math.equation(numbering:"(1)")
  show math.equation: set text(size:10.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.caption: set text(size:9pt)
  show figure.caption: set par(first-line-indent:0pt,justify:false,leading:4.5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:4.5pt)
  set table(inset:(x:4pt,y:4pt),stroke:(x,y)=>(top:if y==0 {.5pt},bottom:if y==0 {.5pt}))
  show table:t=>block(breakable:true,stroke:(bottom:.5pt),t)
  set footnote.entry(clearance:9pt,gap:3pt,separator:line(length:36mm,stroke:.4pt))
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,justify:false,leading:4pt)
  if "submission-checklist" in slots {
    block(above:0pt,below:9pt,block-text([*论文自检报告*\ #slots.at("submission-checklist")],justify:true))
  }
  let track=meta.at("review_track",default:"")
  if track=="快速评审" and "expedited-note" in slots {
    block(below:9pt,block-text([*快速评审说明*\ #slots.at("expedited-note")],justify:true))
  }
  align(center,block(below:8pt,sticky:true,block-text([#meta.title#if track=="快速评审" {[（#track）]}],size:22pt,font:latin-serif.slice(0,5)+zh-sans)))
  let units(a)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="")
  let all-units=aa.map(units).flatten()
  let affiliations=all-units.map(u=>u.name).dedup()
  let numbered=affiliations.len()>1
  let ids(a)=units(a).map(u=>str(affiliations.position(x=>x==u.name)+1)).dedup().join(",")
  let english-unit(name)={let u=all-units.find(u=>u.name==name and u.at("name_en",default:"")!="");if u==none{name}else{u.name_en}}
  let author-block(en:false)=if aa.len()>0 {
    if not en or aa.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {align(center,block(below:5pt,block-text(aa.filter(a=>not en or a.at("name_en",default:"") not in (none,"")).map(a=>{
      let name=if en{a.at("name_en",default:a.name)}else{a.name}
      [#name#if numbered and ids(a)!="" {super(ids(a))}]
    }).join(if en{[, ]}else{[　]}),size:if en{10.5pt}else{14pt},font:if en{latin-serif}else{zh-fangsong},lang:if en{"en"}else{"zh"})))}
    if not en or (aa.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or aa.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {for (i, aff) in affiliations.enumerate() {
      align(center,block(block-text([#if numbered {super(str(i+1)); h(.35em)}#if en{english-unit(aff)}else{aff}],size:if en{7.5pt}else{9pt},font:if en{latin-serif}else{zh-serif},lang:if en{"en"}else{"zh"})))
    }}
  }
  author-block()
  if "abstract" in slots {block(block-text([*摘　要*　#slots.abstract],justify:true))}
  if meta.keywords_list.len()>0 {block(block-text([*关键词*　#meta.keywords_list.join("，")]))}
  let clc=meta.at("clc",default:"")
  if clc!="" {block(block-text([*分类号*　#clc]))}
  v(7pt)
  slots.body
  if not blind and "acknowledgements" in slots {block(block-text([*致谢*　#slots.acknowledgements],justify:true))}
  if slots.bibliography not in (none,[]) {
    block(above:10pt,below:6pt,sticky:true,block-text([参考文献],size:10.5pt,font:zh-sans))
    let keys=meta.at("meta_analysis_studies",default:"").split(regex("[,，;；\\s]+"))
    let marked=slots.bib_entries.any(e=>keys.contains(e.key) or keys.contains(e.id))
    if marked {block-text([#text("*") 号表示元分析使用的研究报告。],size:9pt)}
    let paired(e,body)={
      if e.lang=="zh" or e.lang.starts-with("zh-") {
        show regex("\\[\\p{Han}"): t=>[ #linebreak()#t]
        body
      } else {body}
    }
    let refs=slots.at("bib_manual", default: none)+if slots.bib_entries.len() > 0 {
      oni-bib-default(mode:"hanging",entries:slots.bib_entries.map(e=>{
        let mark=keys.contains(e.key) or keys.contains(e.id)
        (..e,body:[#if mark {[#text("*") ]}#paired(e,e.body)])
      }))
    } else {[]}
    render-bib(refs,size:9pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:14pt)
  }
  let en=meta.at("title_en",default:"")
  if en!="" or "abstract-en" in slots or aa.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if en!=""{block(above:14pt,below:7pt,sticky:true,align(center,block-text(en,size:14pt,font:latin-serif,lang:"en")))}
    author-block(en:true)
  }
  if "abstract-en" in slots {
    block(below:6pt,sticky:true,align(center,block-text([*Abstract*],font:latin-serif,lang:"en")))
    block-text(slots.at("abstract-en"),font:latin-serif,lang:"en",justify:true,indent:2em)
  }
  if meta.keywords_en_list.len()>0 {
    block(block-text([*Keywords:* #meta.keywords_en_list.join(", ")],font:latin-serif,lang:"en"))
  }
  if "appendix" in slots {
    heading(numbering:none)[附录]
    counter(heading).update(0)
    set heading(numbering:"A.1")
    slots.appendix
  }
}
