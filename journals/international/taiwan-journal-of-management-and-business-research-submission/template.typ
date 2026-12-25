#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:)) = {
  let english=meta.lang_code.starts-with("en")
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({if english{[(Continued)]}else{[（續）]};v(4pt)})},repeat-caption:true)
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let part=meta.at("submission_part",default:"all")
  let signed=not meta.is_blind and part!="manuscript"
  let authors=if signed{meta.authors}else{()}
  let face=if english{latin-serif}else{zh-strong}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:face,size:12pt,lang:if english{"en"}else{"zh"},region:if english{"US"}else{"TW"},top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:3pt,justify:true)
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:40mm,stroke:.5pt),gap:3pt,clearance:7pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let front(c,font:face,size:12pt,weight:"regular",pos:left,above:5pt,below:5pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:pos==left)
      align(pos,c)
    })
  }
  let all-info=(authors.len()>0 or ("author_bio","contact","funding").any(k=>has(m(k))) or has(s("acknowledgements"))) and signed
  let zh-title=if english{m("chinese_title")}else{meta.title}
  let en-title=if english{meta.title}else{m("title_en")}
  if part=="info" or (part=="all" and all-info){
    front([《管理學報》作者資料],font:zh-strong,size:18pt,weight:"bold",pos:center,sticky:true)
    if has(zh-title){front(zh-title,font:zh-strong,size:14pt,weight:"bold",pos:center,sticky:true)}
    if has(en-title){front(en-title,font:latin-serif,size:14pt,weight:"bold",pos:center,sticky:true)}
    if signed{
      for a in authors{
        front([#strong[#a.name]#if has(a.at("name_en",default:"")){[　#a.name_en]}],sticky:true)
        let units=a.at("affiliation_list",default:()).map(u=>u.name).filter(has)
        if units.len()>0{front(units.join("；"))}
        let en=a.at("affiliation_list",default:()).map(u=>u.at("name_en",default:"")).filter(has)
        if en.len()>0{front(en.join("; "),font:latin-serif)}
        if has(a.at("email",default:"")){front([E-mail: #a.email],font:latin-serif)}
      }
      if has(m("author_bio")){front([作者職稱：#m("author_bio")])}
      if has(m("contact")){front([通訊作者：#m("contact")])}
      if has(m("funding")){front([研究經費：#m("funding")])}
      if has(s("acknowledgements")){front([致謝：#s("acknowledgements")])}
    }
    if part=="all"{pagebreak()}
  }
  if part in ("all","manuscript"){
    if has(zh-title){front(zh-title,font:zh-strong,size:18pt,weight:"bold",pos:center,below:10pt,sticky:true)}
    if has(en-title){front(en-title,font:latin-serif,size:18pt,weight:"bold",pos:center,below:10pt,sticky:true)}
    if english{
      if has(m("chinese_abstract")){front([#strong[摘要：]#m("chinese_abstract")],font:zh-strong)}
      if has(s("abstract")){front([#strong[Abstract: ]#s("abstract")],font:latin-serif)}
      if has(m("chinese_keywords")){front([#strong[關鍵字：]#m("chinese_keywords")],font:zh-strong)}
      if meta.keywords_list.len()>0{front([#strong[Key Words: ]#meta.keywords_list.join(", ")],font:latin-serif,below:10pt)}
    }else{
      if has(s("abstract")){front([#strong[摘要：]#s("abstract")],font:zh-strong)}
      if has(s("abstract-en")){front([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
      if meta.keywords_list.len()>0{front([#strong[關鍵字：]#meta.keywords_list.join("、")],font:zh-strong)}
      if meta.keywords_en_list.len()>0{front([#strong[Key Words: ]#meta.keywords_en_list.join(", ")],font:latin-serif,below:10pt)}
    }
    set heading(numbering:(..v)=>{
      let ns=v.pos()
      if ns.len()<=4{none}else{numbering(("1.","(1)","a.","(a)").at(calc.min(ns.len() - 5,3)),ns.last())}
    })
    show heading:set text(font:face,size:10pt,weight:"bold")
    show heading.where(level:1):set text(size:18pt)
    show heading.where(level:1):set align(center)
    show heading.where(level:2):set text(size:12pt)
    show heading.where(level:3):set text(size:11pt)
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set block(width:100%,above:7pt,below:7pt,sticky:true)
    set figure(numbering:"1",gap:4pt)
    show figure:set block(above:6pt,below:6pt)
    show figure.where(kind:image):set figure(supplement:if english{[Figure]}else{[圖]})
    show figure.where(kind:table):set figure(supplement:if english{[Table]}else{[表]})
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure.caption(position:top)
    set figure.caption(separator:h(.5em))
    show figure.caption:c=>block(width:100%,sticky:c.position==top,{
      set text(size:11pt,weight:"bold")
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      align(center,c)
      if c.position==top{v(4pt)}
    })
    set table(align:center+top)
    show table.cell:set text(size:11pt)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    set math.equation(numbering:"(1)",supplement:if english{[Equation]}else{[式]})
    s("body")
    if has(s("notes")){s("notes")}
    let manual=s("bib_manual")
    let all=slots.at("bib_entries",default:())
    if has(manual) or all.len()>0{
      heading(numbering:none,if english{[References]}else{[參考文獻]})
      if has(manual){manual}
      if all.len()>0{
        let ordered=all.filter(e=>e.lang=="zh")+all.filter(e=>e.lang!="zh")
        oni-bib-default(mode:"hanging",entries:ordered,hanging-indent:2em,leading:3pt,entry-spacing:3pt)
      }
    }
    if has(s("appendix")){heading(numbering:none,if english{[Appendix]}else{[附錄]});s("appendix")}
    if has(m("english_summary")){
      pagebreak()
      front([English Summary],font:latin-serif,size:18pt,weight:"bold",pos:center,sticky:true)
      set text(font:latin-serif,lang:"en")
      for para in m("english_summary").split("\n").filter(has){para;parbreak()}
    }
  }
  if part=="reviewers" or (part=="all" and signed and has(m("reviewers"))){
    if part=="all"{pagebreak()}
    front([建議審查委員名單],font:zh-strong,size:18pt,weight:"bold",pos:center,sticky:true)
    front(meta.title,size:14pt,pos:center)
    if signed{
      for line in m("reviewers").split("\n").filter(has){front(line)}
    }
  }
}
