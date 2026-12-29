#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:)) = {
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let english=meta.lang_code.starts-with("en")
  let main-font=if english{latin-serif}else{zh-serif}
  let continuation=if english{[(continued)]}else{[（續）]}
  show: oni-academic-defaults.with(quote-inset:(x:2em),continued:(i,last)=>if i>0{block(width:100%,{align(left,continuation);v(4pt)})},repeat-caption:true,table-align:left)
  show: oni-figures
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:25.4mm,right:25.4mm),numbering:"1",number-align:bottom+center)
  set text(font:main-font,lang:if english{"en"}else{"zh"},region:if english{"US"}else{"TW"},size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:40mm,stroke:.5pt),clearance:7pt,gap:4pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  let row(body,face:main-font,size:12pt,pos:left,weight:"regular",above:6pt,below:6pt,sticky:false)=if has(body){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face) if face!=none
      set text(size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
      align(pos,body)
    })
  }
  let title-page(title,abstract,keys,en:false,primary:false)={
    let face=if en{latin-serif}else{none}
    if has(title){row(title,face:face,size:18pt,weight:"bold",pos:center,above:18pt,below:18pt,sticky:true)}
    if primary and named{
      for a in authors{
        row(a.name,face:face,pos:center,above:3pt,below:3pt,sticky:true)
        let units=a.affiliation_list.map(u=>if en and has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
        if units.len()>0{row(units.join(if en{", "}else{"、"}),face:face,pos:center,above:3pt,below:3pt)}
      }
    }
    if has(abstract){row(abstract,face:face)}
    if has(keys){
      row([#text(weight:"bold")[#if en{[Keywords: ]}else{[關鍵詞：]}]#keys],face:face,above:12pt)
    }
  }
  let chinese-abstract={
    for (key, label) in (("purpose","研究目的"),("literature","主要理論與文獻"),("methods","研究設計與方法"),("results","研究結論與原創性"),("application","實務建議與應用")){
      let value=m("chinese_"+key)
      if has(value){
        strong(label)
        [：#value]
        parbreak()
      }
    }
  }
  let zh-title=if english{m("chinese_title")}else{meta.title}
  let zh-abstract=if english{chinese-abstract}else{s("abstract")}
  let zh-keys=if english{m("chinese_keywords")}else{meta.keywords_list.join("、")}
  let en-title=if english{meta.title}else{m("title_en")}
  let en-abstract=if english{s("abstract")}else{s("abstract-en")}
  let en-keys=if english{meta.keywords_list.join(", ")}else{meta.keywords_en_list.join(", ")}
  let zh-present=has(zh-title) or has(zh-abstract) or has(zh-keys)
  let en-present=has(en-title) or has(en-abstract) or has(en-keys)
  if zh-present{oni-passage("zh-TW",title-page(zh-title,zh-abstract,zh-keys,primary:not english or not en-present))}
  if en-present{
    if zh-present{pagebreak(weak:true)}
    title-page(en-title,en-abstract,en-keys,en:true,primary:english or not zh-present)
  }
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    if zh-present or en-present{pagebreak(weak:true)}
  }
  let hnum(..ns)={
    let n=ns.pos()
    let pats=("壹、","一、","（一）","1.","(1)")
    if english{
      n.map(str).join(".")+if n.len()==1{"."}else{""}
    }else{
      numbering(pats.at(calc.min(n.len() - 1,4)),n.last()).replace("贰","貳").replace("叁","參").replace("陆","陸").replace("万","萬").replace("亿","億")
    }
  }
  set heading(numbering:hnum)
  show heading:set text(font:main-font,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set align(if english{left}else{center})
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(style:if english{"italic"}else{"normal"})
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:2):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:3):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set block(width:100%,above:12pt,below:12pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:9pt,below:9pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:9pt,below:9pt,sticky:true)
  show heading.where(level:4):it=>if english{strong[#counter(heading).display(it.numbering) #it.body. ]}else{block(width:100%,above:9pt,below:9pt,sticky:true,it)}
  show heading.where(level:5):it=>if english{strong(emph([#counter(heading).display(it.numbering) #it.body. ]))}else{strong[#counter(heading).display(it.numbering)#it.body。 ]}
  show quote.where(block:true):set text(font:if english{latin-serif}else{zh-kai},style:if english{"italic"}else{"normal"},size:12pt)
  show quote.where(block:true):set block(above:12pt,below:12pt)
  set figure(numbering:"1",gap:4pt)
  set figure.caption(position:top)
  show figure:set block(above:12pt,below:12pt)
  show figure:set align(left)
  show figure.where(kind:image):set figure(supplement:if english{[Figure]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if english{[Table]}else{[表]})
  show figure.caption:c=>block(width:100%,sticky:true,{
    set text(size:12pt)
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
    if c.numbering!=none{
      align(left,strong([#c.supplement #c.counter.display(c.numbering)]))
      parbreak()
    }
    align(left,if english{emph(c.body)}else{c.body})
    v(4pt)
  })
  set table(align:center+top)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  set math.equation(numbering:"(1)",supplement:if english{[Equation]}else{[式]})
  if has(s("body")){
    oni-run-in-headings(s("body"),levels:if english{(4,5)}else{(5,)})
  }
  if has(s("notes")){s("notes")}
  let manual=s("bib_manual")
  let all=slots.at("bib_entries",default:())
  if has(manual) or all.len()>0{
    heading(numbering:none)[#if english{[References]}else{[參考文獻]}]
    if has(manual){manual}
    if all.len()>0{
      let ordered=all.filter(e=>e.lang=="zh")+all.filter(e=>e.lang!="zh")
      oni-bib-default(mode:"hanging",entries:ordered,hanging-indent:2em,leading:6pt,entry-spacing:6pt)
    }
  }
  if has(s("appendix")){
    let appendix-content = s("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { (if english {"Appendix "} else {"附錄 "})+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:if english {[Appendix]} else {[附錄]})
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[#if english {[Appendix A]} else {[附錄 A]}]
        }
    oni-run-in-headings(appendix-content,levels:if english{(4,5)}else{(5,)})
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if named and has(s("acknowledgements")){
    heading(numbering:none)[#if english{[Acknowledgments]}else{[誌謝]}]
    s("acknowledgements")
  }
}
