#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:)) = {
  let english=meta.lang_code.starts-with("en")
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let part=meta.at("submission_part",default:"all")
  let signed=not meta.is_blind and part!="manuscript"
  let authors=if signed{meta.authors}else{()}
  let continuation(i,last)=if i>0{
    context {
      let fs=query(selector(figure.where(kind:table)).before(here()))
      if fs.len()>0{
        let f=fs.last()
        block(width:100%,{
          set text(weight:"bold")
          align(left,[#f.supplement #numbering(f.numbering,..f.counter.at(f.location()))#if english{[ (continued)]}else{[（續）]}])
          v(4pt)
        })
      }
    }
  }
  show: oni-academic-defaults.with(continued:continuation,repeat-caption:false)
  show: oni-figures.with(layout:p=>{
    p.words
    align(left,p.captions)
    p.body
    if p.note!=none{block(width:100%,above:5pt,align(left,p.note))}
    p.footnotes
  })
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:20mm,bottom:20mm,left:26mm,right:26mm),numbering:"1",number-align:bottom+center)
  set text(font:if english{latin-serif}else{zh-serif},lang:if english{"en"}else{"zh"},region:if english{"US"}else{"TW"},size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:40mm,stroke:.5pt),clearance:7pt,gap:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let front(c,face:zh-serif,size:12pt,weight:"regular",pos:left,above:6pt,below:6pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:pos==left)
      align(pos,c)
    })
  }
  let cover-present=authors.len()>0 or (signed and ("author_bio","contact","funding","blind_confirmation","conflicts","ai_disclosure","copyright_declaration").any(k=>has(m(k))))
  let zh-title=if english{m("chinese_title")}else{meta.title}
  let en-title=if english{meta.title}else{m("title_en")}
  let cover-row(title,content)=if has(content){
    block(width:100%,stroke:.5pt,inset:(x:6pt,y:7pt),below:0pt,{
      set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
      strong(title)
      parbreak()
      content
    })
  }
  if part=="cover" or (part=="all" and signed and cover-present){
    set page(numbering:none)
    front([《公共行政學報》投稿文章封面頁],face:zh-strong,size:16pt,weight:"bold",pos:center,sticky:true)
    cover-row([稿件題目],{
      if has(zh-title){[中文：#zh-title];parbreak()}
      if has(en-title){[英文：#en-title]}
    })
    cover-row([稿件類型],if m("article_type")=="review"{[評論論文（Review Article）]}else{[研究論文（Research Article）]})
    if signed{
      for (i,a) in authors.enumerate(){
        cover-row([作者 #(i+1)],{
          [姓名：#a.name]
          if has(a.at("name_en",default:"")){parbreak();[English name: #a.name_en]}
          let units=a.at("affiliation_list",default:()).map(u=>u.name).filter(has)
          if units.len()>0{parbreak();[任職單位：#units.join("；")]}
          let en=a.at("affiliation_list",default:()).map(u=>u.at("name_en",default:"")).filter(has)
          if en.len()>0{parbreak();[Affiliation: #en.join("; ")]}
          if has(a.at("email",default:"")){parbreak();[E-mail: #a.email]}
          if has(a.at("orcid",default:"")){parbreak();[ORCID: #a.orcid]}
        })
      }
      for (k,label) in (author_bio:[作者職稱],contact:[通訊作者],funding:[研究經費],blind_confirmation:[作者檢核確認],conflicts:[利益衝突聲明],ai_disclosure:[生成式人工智慧工具使用揭露],copyright_declaration:[著作權聲明]){
        cover-row(label,m(k))
      }
      if has(s("acknowledgements")){cover-row([致謝],s("acknowledgements"))}
    }
    if part=="all"{pagebreak(weak:true)}
  }
  if part in ("all","manuscript"){
    if part=="all" and signed and cover-present{counter(page).update(1)}
    front(meta.title,face:if english{latin-serif}else{zh-serif},size:24pt,weight:"bold",pos:center,below:18pt,sticky:true)
    if has(s("abstract")){
      front(if english{[Abstract]}else{[《摘要》]},face:if english{latin-serif}else{zh-kai},size:14pt,weight:"bold",pos:center,sticky:true)
      s("abstract")
    }
    if meta.keywords_list.len()>0{
      front([#strong[#if english{[Keywords: ]}else{[［關鍵詞］：]}]#meta.keywords_list.join(if english{", "}else{"、"})],face:if english{latin-serif}else{zh-kai},size:12pt)
    }
    if has(s("body")) and (has(s("abstract")) or meta.keywords_list.len()>0){pagebreak()}
    set heading(numbering:(..v)=>{
      let ns=v.pos()
      let n=numbering((if english{("I.","A.","(A)","1.","(1)","a.","(a)")}else{("壹、","一、","（一）","1.","(1)","a.","(a)")}).at(calc.min(ns.len()-1,6)),ns.last())
      if english{n}else{n.replace("贰","貳").replace("叁","參").replace("陆","陸")}
    })
    show heading:set text(font:if english{latin-serif}else{zh-strong},size:12pt,weight:"bold")
    show heading.where(level:1):set text(size:16pt)
    show heading.where(level:2):set text(size:14pt)
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set block(width:100%,above:7pt,below:7pt,sticky:true)
    show quote.where(block:true):set text(font:if english{latin-serif}else{zh-kai})
    show quote.where(block:true):set block(inset:(x:2em))
    set figure(numbering:"1",gap:4pt)
    set figure.caption(position:top)
    show figure:set block(width:100%,above:10pt,below:10pt)
    show figure:set align(left)
    show figure.where(kind:image):set figure(supplement:if english{[Figure]}else{[圖]})
    show figure.where(kind:table):set figure(supplement:if english{[Table]}else{[表]})
    show figure.caption:c=>block(width:100%,sticky:true,{
      set text(size:12pt)
      set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:5pt)
      if c.numbering!=none{align(left,strong([#c.supplement #c.counter.display(c.numbering)]));parbreak()}
      align(left,if english{emph(c.body)}else{c.body})
      v(4pt)
    })
    set table(align:center+top)
    show table.cell:set text(size:11pt)
    show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    set math.equation(numbering:"(1)",supplement:if english{[Equation]}else{[式]})
    s("body")
    if has(s("notes")){s("notes")}
    let manual=s("bib_manual")
    let all=slots.at("bib_entries",default:())
    if has(manual) or all.len()>0{
      heading(numbering:none,if english{[References]}else{[參考文獻]})
      if has(manual){manual}
      if all.len()>0{
        let ordered=if english{all}else{all.filter(e=>e.lang=="zh")+all.filter(e=>e.lang!="zh")}
        oni-bib-default(mode:"hanging",entries:ordered,hanging-indent:2em,leading:7pt,entry-spacing:7pt)
      }
    }
    if has(s("appendix")){
      let app-label = if english { [Appendix] } else { [附錄] }
      let app = s("appendix")
      let app-number(..args) = {
        let ns = args.pos()
        if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
      }
      let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
      set heading(numbering: app-number, supplement: app-label)
      counter(heading).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      show heading.where(level: 1): h => {
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        h
      }
      show figure.where(kind: image): set figure(numbering: app-item-number)
      show figure.where(kind: table): set figure(numbering: app-item-number)
      show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
      let children = app.at("children", default: (app,))
      if not children.any(h => h.func() == heading and h.depth == 1) {
        heading(numbering: none, [#app-label A])
        counter(heading).update(1)
      }
      app
    }
    if english and (has(m("chinese_title")) or has(m("chinese_abstract")) or has(m("chinese_keywords"))){
      pagebreak()
      set text(font:zh-serif,lang:"zh",region:"TW")
      front(m("chinese_title"),size:24pt,weight:"bold",pos:center,sticky:true)
      if has(m("chinese_abstract")){front([《摘要》],face:zh-kai,size:14pt,pos:center,sticky:true);m("chinese_abstract")}
      if has(m("chinese_keywords")){front([［關鍵詞］：#m("chinese_keywords")],face:zh-kai)}
    }else if not english and (has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0){
      pagebreak()
      set text(font:latin-serif,lang:"en")
      front(m("title_en"),face:latin-serif,size:22pt,weight:"bold",pos:center,sticky:true)
      if has(s("abstract-en")){front([Abstract],face:latin-serif,size:14pt,weight:"bold",pos:center,sticky:true);s("abstract-en")}
      if meta.keywords_en_list.len()>0{front([#strong[Keywords: ]#meta.keywords_en_list.join(", ")],face:latin-serif)}
    }
  }
}
