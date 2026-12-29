#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:)) = {
  let en=meta.lang_code=="en"
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({if en{[(Continued)]}else{[（續）]};v(4pt)})},repeat-caption:true)
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let attachment=m("document_kind")=="author-info"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let face=if en{latin-serif}else{zh-serif}
  let body-size=if en{12pt}else{11pt}
  let body-gap=if en{12pt}else{8pt}
  let tokens(x)=if has(x){str(x).split().filter(has)}else{()}
  let traditional=tokens(m("traditional_keys"))
  let wanted=tokens(m("order_keys"))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:if en{25.4mm}else{28mm},numbering:"1",number-align:bottom+center)
  set text(font:face,size:body-size,lang:if en{"en"}else{"zh"},region:if en{none}else{"TW"},top-edge:body-size,bottom-edge:0pt)
  set par(first-line-indent:(amount:if en{.5in}else{2em},all:true),leading:body-gap,spacing:body-gap,justify:not en)
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:45mm,stroke:.5pt),gap:3pt,clearance:7pt)
  show footnote.entry:set text(font:face,size:if en{10pt}else{8.5pt},top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  let row(c,face:face,size:body-size,weight:"regular",pos:left,above:6pt,below:6pt,sticky:false,indent:0pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:if en{size}else{8pt},spacing:if en{size}else{8pt},justify:not en and pos==left)
      align(pos,c)
    })
  }
  row(meta.title,size:if en{12pt}else{16pt},weight:if en{"regular"}else{"bold"},pos:center,above:12pt,below:14pt,sticky:true)
  let author-info()=if named{
    if authors.len()>0{row([作者資料 / Contributor information],weight:"bold",size:14pt,pos:center)}
    for a in authors{
      row(a.name,size:12pt,weight:"bold",sticky:true)
      if has(a.at("name_en",default:"")){row(a.name_en,face:latin-serif)}
      for u in a.at("affiliation_list",default:()){
        if has(u.name){row(u.name)}
        if has(u.at("name_en",default:"")){row(u.name_en,face:latin-serif)}
      }
      if has(a.at("email",default:"")){row(a.email,face:latin-serif)}
    }
    if has(m("author_bio")){row([職稱：#m("author_bio")])}
    if has(m("contact")){row([聯絡資料：#m("contact")])}
    if has(m("funding")){row([資助項目：#m("funding")])}
    if has(s("acknowledgements")){row(s("acknowledgements"))}
  }
  if attachment{author-info()}else{
    let first-abstract=if en and has(s("abstract-en")){s("abstract-en")}else{s("abstract")}
    let first-keys=if en and meta.keywords_en_list.len()>0{meta.keywords_en_list}else{meta.keywords_list}
    if has(first-abstract){
      row(if en{[Abstract]}else{[摘要]},face:if en{latin-serif}else{zh-kai},size:if en{14pt}else{16pt},weight:"bold",pos:center,above:18pt,sticky:true)
      row(first-abstract,face:if en{latin-serif}else{zh-kai},size:if en{12pt}else{11pt},indent:if en{.5in}else{2em})
    }
    if first-keys.len()>0{row([#strong(if en{[Key words: ]}else{[關鍵詞：]})#first-keys.join(if en{", "}else{"、"})],face:if en{latin-serif}else{zh-kai},below:12pt)}
    if not en and has(s("body")) and has(first-abstract){pagebreak(weak:true)}
    set heading(numbering:if en{"1.1"}else{(..v)=>{
      let n=v.pos()
      let patterns=("一、","（一）","1.","（1）","a)")
      numbering(patterns.at(calc.min(n.len()-1,4)),n.last())
    }})
    show heading:set text(font:face,size:body-size,weight:if en{"regular"}else{"bold"})
    show heading.where(level:1):set text(size:if en{12pt}else{14pt})
    show heading.where(level:1):set align(center)
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set block(width:100%,above:10pt,below:10pt,sticky:true)
    show quote.where(block:true):q=>block(width:100%,{
      set text(font:if en{latin-serif}else{zh-kai})
      set par(first-line-indent:0pt)
      pad(left:if en{.5in}else{3em},q.body)
    })
    set figure(numbering:if en{"1"}else{"一"},gap:4pt)
    show figure:set block(above:6pt,below:6pt)
    show figure.where(kind:image):set figure(supplement:if en{[Fig.]}else{[圖]})
    show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure.caption(position:top)
    set figure.caption(separator:h(.5em))
    show figure.caption:c=>block(width:100%,sticky:c.position==top,{
      set text(size:10pt)
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      align(center,c)
      if c.position==top{v(4pt)}
    })
    set table(align:(x,y)=>if y==0{center+top}else{left+top})
    show table.cell:set text(size:10pt)
    show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    set math.equation(numbering:"(1)",supplement:if en{[Eq.]}else{[式]})
    s("body")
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
          if ns.len() == 1 { "附錄 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附錄])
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
          heading(numbering:none)[附錄 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
    if has(s("notes")){s("notes")}
    let entries=slots.at("bib_entries",default:()).map(e=>{let copy=e;copy.insert("label",none);copy})
    let manual=s("bib_manual")
    if has(manual) or entries.len()>0{
      if en{pagebreak(weak:true)}
      row(if en{[Works Cited]}else{[引用書目]},size:if en{12pt}else{14pt},weight:if en{"regular"}else{"bold"},pos:center,above:12pt,sticky:true)
      if has(manual){manual}
      if slots.bib_entries.any(e=>e.label!=none){
        oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:if en{.5in}else{2em},leading:if en{12pt}else{6pt},entry-spacing:if en{12pt}else{6pt})
      }else{
        if en{
          oni-bib-default(mode:"hanging",entries:entries,hanging-indent:.5in,leading:12pt,entry-spacing:12pt)
        }else{
          let is-old(e)=e.type=="classic" or e.key in traditional or e.id in traditional
          let is-news(e)=e.type in ("article-newspaper","article-magazine")
          let is-web(e)=e.type in ("webpage","post","post-weblog")
          let old=entries.filter(is-old)
          let news=entries.filter(e=>not is-old(e) and is-news(e))
          let web=entries.filter(e=>not is-old(e) and is-web(e))
          let modern=entries.filter(e=>not is-old(e) and not is-news(e) and not is-web(e))
          let sort(e,western:false)={
            let a=wanted.position(k=>k==e.key or k==e.id)
            if a==none{wanted.len()+if western{e.order}else{e.index}}else{a}
          }
          let ordered(es,western:false)=es.sorted(key:e=>sort(e,western:western))
          let print-entries(es)={
            let cjk=es.filter(e=>e.lang in ("zh","ja","ko"))
            let other=es.filter(e=>e.lang not in ("zh","ja","ko"))
            if cjk.len()>0{oni-bib-default(mode:"hanging",entries:ordered(cjk),hanging-indent:2em,leading:6pt,entry-spacing:6pt)}
            if other.len()>0{oni-bib-default(mode:"hanging",entries:ordered(other,western:true),hanging-indent:2em,leading:6pt,entry-spacing:6pt)}
          }
          let section=0
          for (caption,es) in (([傳統文獻],old),([近人論著],modern),([報刊文獻],news),([網路資料],web)){
            if es.len()>0{
              section+=1
              row([#numbering("一、",section)#caption],weight:"bold",sticky:true)
              print-entries(es)
            }
          }
        }
      }
    }
    if not en and (has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0){
      pagebreak(weak:true)
      if has(m("title_en")){row(m("title_en"),face:latin-serif,size:16pt,weight:"bold",pos:center,sticky:true)}
      if has(s("abstract-en")){row([Abstract],face:latin-serif,size:14pt,weight:"bold",pos:center,sticky:true);row(s("abstract-en"),face:latin-serif,size:11pt,indent:2em)}
      if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join(", ")],face:latin-serif,size:11pt)}
    }
    if en and (has(m("title_zh")) or has(m("keywords_zh")) or (has(s("abstract")) and has(s("abstract-en")))){
      pagebreak(weak:true)
      if has(m("title_zh")){row(m("title_zh"),face:zh-serif,size:16pt,weight:"bold",pos:center,sticky:true)}
      if has(s("abstract")) and has(s("abstract-en")){row([摘要],face:zh-kai,size:14pt,weight:"bold",pos:center,sticky:true);row(s("abstract"),face:zh-kai,size:11pt,indent:2em)}
      if has(m("keywords_zh")){row([#strong[關鍵詞：]#m("keywords_zh")],face:zh-kai,size:11pt)}
    }
    if named and (authors.len()>0 or has(m("author_bio")) or has(m("contact")) or has(m("funding")) or has(s("acknowledgements"))){
      row(if en{[Identifying details are retained here for the named draft. For submission, enable anonymous review for the manuscript and export the author information attachment separately.]}else{[具名核對稿保留下列作者資料。投稿時請啟用匿名審查，再另外輸出作者資料附件。]},size:if en{10pt}else{9pt},above:12pt)
      author-info()
    }
  }
}
