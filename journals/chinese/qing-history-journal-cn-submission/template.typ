#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6.csl")
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let size=10.5pt
  let pitch=16pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:216mm,height:291mm,margin:(inside:32mm,outside:29mm,top:26mm,bottom:27mm),
    binding:left,numbering:"1",footer:context align(if calc.odd(here().page()){right}else{left},
      text(font:latin-serif,size:10.5pt,str(counter(page).get().first()))))
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let section(..n)={
    let p=n.pos()
    let v=p.last()
    if p.len()==1{[#numbering("一",v)、]}
    else if p.len()==2{[（#numbering("一",v)）]}
    else if p.len()==3{[#v. ]}
    else{[（#v）]}
  }
  set heading(numbering:section)
  show heading:hd=>context{
    let n=if hd.numbering==none{[]}else{numbering(hd.numbering,..counter(heading).at(hd.location()))}
    let fs=if hd.level==1{12pt}else{size}
    block(width:100%,sticky:true,above:if hd.level==1{pitch}else{lead},below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      align(if hd.level==1{center}else{left},
        pad(left:if hd.level==1{0pt}else{2em},
          text(font:if hd.level==1{zh-serif}else if hd.level==2{zh-sans}else{zh-serif},
            weight:"bold",size:fs,top-edge:fs,bottom-edge:0pt,[#n#hd.body])))
    })
  }
  let cite-targets=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if not other-style and (l.dest in cite-targets) {l.body}else{l}
  let circ(n)=if n <= 20{numbering("①",n)}else{str(n)}
  let notes=(
    if g("received_date")!=""{[［收稿日期］ #g("received_date")]},
    if authors.len()>0{
      if g("author_bio")!=""{[［作者简介］ #g("author_bio")]}
      else{[［作者简介］ #authors.map(a=>[
        #a.name#if a.affiliation_list.len()>0{[，#a.affiliation_list.map(u=>u.name).dedup().join("；")]}
      ]).join("；")]}
    },
    if not meta.is_blind and g("funding")!=""{[［基金项目］ #g("funding")]},
    if not meta.is_blind and has("acknowledgements"){[致谢：#s("acknowledgements")]},
  ).filter(x=>x!=none)
  let has-note=notes.len()>0
  set footnote.entry(separator:line(length:30%,stroke:.4pt),gap:3pt,clearance:9pt)
  show footnote.entry:set text(font:zh-serif,size:8.3pt,top-edge:8.3pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  let full(c,font:zh-serif,fs:size,weight:"regular",where:left,gap:lead,sticky:false)=block(
    width:100%,above:gap,below:gap,sticky:sticky,align(where,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(5pt,pitch - fs),spacing:lead,justify:where==left)
      c
    }))
  full([#meta.title#if has-note{footnote(numbering:_=>[],notes.join(linebreak()))}],font:zh-sans,fs:22.5pt,where:center,gap:15pt)
  if g("subtitle")!=""{full([——#g("subtitle")],font:zh-kai,fs:16pt,where:center,gap:13pt)}
  if authors.len()>0{full(authors.map(a=>a.name).join("　"),font:zh-kai,fs:16pt,where:center,gap:15pt)}
  if has("abstract") or meta.keywords_list.len()>0 or g("classification")!="" or g("document_code")!="" or g("article_number")!=""{
    block(width:100%,above:pitch,below:pitch,{
      line(length:100%,stroke:.35pt)
      v(4pt,weak:true)
      set text(font:zh-kai,size:9.5pt,top-edge:9.5pt,bottom-edge:0pt)
      set par(first-line-indent:(amount:2em,all:true),leading:7.5pt,spacing:4.5pt,justify:true)
      if has("abstract"){[#text(font:zh-sans)[［摘要］]#h(.8em)#s("abstract")];parbreak()}
      if meta.keywords_list.len()>0{[#text(font:zh-sans)[［关键词］]#h(.8em)#meta.keywords_list.join("　")];parbreak()}
      if g("classification")!=""{[#text(font:zh-sans)[［中图分类号］]#g("classification")#h(.8em)]}
      if g("document_code")!=""{[#text(font:zh-sans)[［文献标识码］]#g("document_code")#h(.8em)]}
      if g("article_number")!=""{[#text(font:zh-sans)[［文章编号］]#g("article_number")]}
      v(4pt,weak:true)
      line(length:100%,stroke:.35pt)
    })
  }
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.8em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:lead,below:lead)
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(stroke:.35pt,align:(x,y)=>if y==0{center}else{left+top},inset:3pt)
  show table.cell:set text(font:zh-serif,size:8.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:table):f=>context{
    let kids=f.body.fields().at("children",default:(f.body,))
    let t=kids.first()
    if f.caption==none or t.func()!=table{f}else{
      let tfields=t.fields()
      let children=tfields.remove("children")
      let header=children.first()
      if header.func()!=table.header{f}else{
        let hfields=header.fields()
        let cells=hfields.remove("children")
        let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
        let anchor=label("qing-table-start-"+str(no))
        let continuation=context{
          let first=query(anchor).at(0,default:none)
          if first!=none and here().page()>first.location().page(){
            block(width:100%,align(right,text(font:zh-kai,size:8.5pt)[（续表）]))
            v(4pt,weak:false)
          }
        }
        let replacement=table(..tfields,table.header(..hfields,
          table.cell(colspan:t.columns.len(),stroke:none,inset:0pt,continuation),..cells),..children.slice(1))
        block(width:100%,breakable:true,{
          block(sticky:true,{[#metadata(none)#anchor];f.caption})
          replacement
          kids.slice(1).join()
        })
      }
    }
  }
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
  if has("appendix"){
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
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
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
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  let manual-bib = slots.at("bib_manual", default:none)
  if other-style and (slots.bib_entries.len() > 0 or manual-bib not in (none, [], [ ], "")) {
    parbreak()
    slots.at("bibliography", default:none)
  } else if not other-style and manual-bib not in (none, [], [ ], "") {
    let bib-lang=meta.at("lang",default:"zh-CN")
    let review-note=if bib-lang in ("zh-TW","zh-HK","zh-Hant"){[手錄文獻只在完整核對稿中顯示，不屬於正式投稿正文；該刊依注釋體例排引文。]}
      else if bib-lang.starts-with("zh"){[手录文献只在完整核对稿中显示，不属于正式投稿正文；该刊依注释体例排引文。]}
      else{[Manually entered references are shown only in the complete checking copy, not in the note-style submission.]}
    block(width:100%,above:6pt,below:6pt,review-note)
    if meta.at("output_part",default:"complete")=="complete"{slots.at("bib_manual",default:none)}
  }
  if has("references-en"){
    set text(font:latin-serif,size:9pt)
    block(width:100%,sticky:true,above:pitch,below:lead,strong[References])
    s("references-en")
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    if g("title_en")!=""{full(g("title_en"),font:latin-serif,fs:10.5pt,weight:"bold",where:center,gap:pitch,sticky:true)}
    let a=authors.filter(a=>a.at("name_en",default:"") not in (none,"")).map(a=>{
      let units=a.affiliation_list.map(u=>u.at("name_en",default:"")).filter(x=>x not in (none,""))
      [#a.name_en#if units.len()>0{[ (#units.join("; "))]}]
    })
    if a.len()>0{full(a.join("; "),font:latin-serif,fs:10.5pt,sticky:true)}
    if has("abstract-en"){full([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{full([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
}
