#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:)) = {
  let english=meta.lang_code.starts-with("en")
  show: oni-academic-defaults.with(continued:(i,last)=>if i==0 {none}else{block({if english{[ (Continued)]}else{[（續）]};v(4pt)})},repeat-caption:true)
  show: oni-caption-en-above
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let authors=if meta.is_blind {()} else {meta.authors}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has)
  let units-en(a)=a.at("affiliation_list",default:()).map(u=>u.at("name_en",default:"")).filter(has)
  let names=authors.map(a=>a.name)
  let noted=authors.filter(a=>units(a).len()>0 or units-en(a).len()>0)
  let note-count=noted.len()
  set document(title:meta.title,author:names)
  set page(width:182mm,height:257mm,margin:(left:21mm,right:21mm,top:27mm,bottom:21mm),numbering:"1",number-align:top+right)
  set text(font:if english{latin-serif}else{zh-serif},size:9pt,lang:if english{"en"}else{"zh"},region:if english{"US"}else{"TW"},top-edge:9pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.4pt,spacing:7.4pt,justify:true)
  set footnote(numbering:n=>str(calc.max(1,n - note-count)))
  set footnote.entry(separator:line(length:35mm,stroke:.5pt),clearance:6pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let front(c,face:zh-serif,size:11pt,weight:"regular",pos:center,above:6pt,below:6pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:pos==left,linebreaks:"optimized")
      align(pos,c)
    })
  }
  front(meta.title,face:if english{latin-serif}else{zh-kai},size:22pt,below:15pt,sticky:true)
  if authors.len()>0{
    front(authors.map(a=>{
      let u=units(a)
      let e=units-en(a)
      let label=if english and has(a.at("name_en",default:"")){a.name_en}else{a.name}
      if u.len()>0 or e.len()>0{
        let i=noted.position(x=>x==a)+1
        let details=(u+e).join(" / ")
        [#label#footnote(numbering:_=>"*"*i,details)]
      }else{label}
    }).join(h(1em)),face:if english{latin-serif}else{zh-kai},size:14pt,below:12pt,sticky:true)
  }
  if has(s("abstract")){
    front(if english{[Abstract]}else{[摘　要]},size:12pt,weight:"bold",sticky:true)
    pad(x:15mm,{
      set par(first-line-indent:(amount:2em,all:true),leading:4pt,spacing:4pt)
      s("abstract")
      if meta.keywords_list.len()>0{parbreak();[#strong[#if english{[Keywords: ]}else{[關鍵字：]}]#meta.keywords_list.join(if english{", "}else{"、"})]}
    })
  }else if meta.keywords_list.len()>0 {front([#if english{[Keywords: ]}else{[關鍵字：]}#meta.keywords_list.join(if english{", "}else{"、"})],size:9pt,pos:left)}
  if authors.len()>0{
    if has(m("funding")){front([#if english{[Funding: ]}else{[研究計畫：]}#m("funding")],size:9pt,pos:left)}
    if has(m("author_bio")){front([#if english{[Author positions: ]}else{[作者職稱：]}#m("author_bio")],size:9pt,pos:left)}
    if has(m("contact")){front([#if english{[Corresponding author: ]}else{[通訊作者：]}#m("contact")],size:9pt,pos:left)}
  }
  set heading(numbering:(..v)=>{
    let ns=v.pos()
    if ns.len()<=1{none}else{numbering((if english{("(a)","1.","(1)")}else{("（一）","1.","（1）")}).at(calc.min(ns.len() - 2,2)),ns.last())}
  })
  show heading:set text(font:zh-strong,size:11pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set align(center)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:7.4pt,below:7.4pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:7.4pt,below:7.4pt)
  show figure.where(kind:image):set figure(supplement:if english{[Figure]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if english{[Table]}else{[表]})
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(font:zh-strong,size:9pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    align(center,c)
    if c.position==top {v(4pt)}
  })
  set table(align:center+top)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:if english{[Equation]}else{[式]})
  s("body")
  if has(s("appendix")){heading(numbering:none,if english{[Appendix]}else{[附錄]});s("appendix")}
  if has(s("notes")){heading(numbering:none,if english{[Notes]}else{[註釋]});s("notes")}
  if authors.len()>0 and has(s("acknowledgements")){heading(numbering:none,if english{[Acknowledgements]}else{[致謝]});s("acknowledgements")}
  let manual=s("bib_manual")
  let all=slots.at("bib_entries",default:())
  if has(manual) or all.len()>0{
    heading(numbering:none,if english{[References]}else{[引用文獻]})
    if has(manual){manual}
    let ordered=all.filter(e=>e.lang=="zh")+all.filter(e=>e.lang=="ja")+all.filter(e=>e.lang=="en")+all.filter(e=>e.lang not in ("zh","ja","en"))
    if ordered.len()>0 {oni-bib-default(mode:"hanging",entries:ordered,hanging-indent:4em,leading:4pt,entry-spacing:4pt)}
  }
  if english {
    set text(font:zh-serif,lang:"zh",region:"TW")
    if has(m("chinese_title")){front(m("chinese_title"),face:zh-kai,size:22pt,above:10pt,sticky:true)}
    if authors.len()>0 and has(m("chinese_title")){front(names.join("　"),face:zh-kai,size:14pt,sticky:true)}
    if has(m("chinese_abstract")){front([摘　要],size:12pt,weight:"bold",sticky:true);pad(x:15mm,m("chinese_abstract"))}
    if has(m("chinese_keywords")){pad(x:15mm,front([關鍵字：#m("chinese_keywords")],size:9pt,pos:left))}
  } else if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    if has(m("title_en")){front(m("title_en"),face:latin-serif,size:18pt,above:10pt,sticky:true)}
    if authors.len()>0{
      let ennames=authors.map(a=>a.at("name_en",default:"")).filter(has)
      if ennames.len()>0{front(ennames.join("　"),face:latin-serif,size:12pt,sticky:true)}
      let us=authors.map(units-en).flatten().dedup()
      if us.len()>0{front(us.join("; "),face:latin-serif,size:9pt)}
    }
    if has(s("abstract-en")){front([Abstract],face:latin-serif,size:12pt,weight:"bold",sticky:true);pad(x:15mm,{set text(font:latin-serif);set par(first-line-indent:(amount:2em,all:true),leading:4pt,spacing:4pt);s("abstract-en")})}
    if meta.keywords_en_list.len()>0{pad(x:15mm,front([#strong[Keywords:] #meta.keywords_en_list.join(", ")],face:latin-serif,size:9pt,pos:left))}
  }
}
