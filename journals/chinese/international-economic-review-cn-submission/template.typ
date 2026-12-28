#import "/__oni__/prelude.typ": *

#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E4%B8%96%E7%95%8C%E7%BB%8F%E6%B5%8E%E4%B8%8E%E6%94%BF%E6%B2%BB/%E4%B8%96%E7%95%8C%E7%BB%8F%E6%B5%8E%E4%B8%8E%E6%94%BF%E6%B2%BB.csl")
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("[1]"))
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let size=10.3pt
  let pitch=17.44pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:33mm,top:28mm,bottom:25mm),
    numbering:"1",footer:context align(if calc.odd(here().page()){right}else{left},text(font:zh-serif,size:8.8pt)[#counter(page).get().first()]))
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let sec(..n)={
    let p=n.pos()
    let i=p.last()
    if p.len()==1{[#numbering("一",i)、]}
    else if p.len()==2{[（#numbering("一",i)）]}
    else if p.len()==3{[#i. ]}
    else{[（#i）]}
  }
  set heading(numbering:sec)
  show heading:hd=>context{
    let n=if hd.numbering==none or (hd.level==1 and hd.numbering==sec){[]}else{numbering(hd.numbering,..counter(heading).at(hd.location()))}
    let fs=if hd.level==1{11.8pt}else{size}
    block(width:100%,sticky:true,above:pitch,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      align(if hd.level==1{center}else{left},pad(left:if hd.level==1{0pt}else{2em},
        text(font:zh-serif,size:fs,[#n#hd.body])))
    })
  }
  let native=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if not other-style and (l.dest in native) {l.body}else{l}
  let bio={
    authors.enumerate().map(((i,a))=>{
      let u=a.affiliation_list.map(x=>x.name).filter(v=>v not in ("",none)).dedup()
      let email=a.at("email",default:"")
      [#a.name#if i>0 and a.at("corresponding",default:false){[（通讯作者）]}#if u.len()>0{[，#u.join("；")]}#if email not in ("",none){[，#email]}]
    }).join("；")
  }
  let notes=if meta.is_blind{()}else{
    (if bio not in ("",[],none) or g("author_bio")!="" or g("author_note")!=""{
       [#text(font:zh-sans)[作者：]#bio#if g("author_bio")!=""{linebreak();g("author_bio")}#if g("author_note")!=""{linebreak();g("author_note")}]
     },
     if g("funding")!="" or has("acknowledgements"){[#text("*")#if g("funding")!=""{g("funding")}#if has("acknowledgements"){[ #s("acknowledgements")]}]}).filter(x=>x!=none)
  }
  set footnote.entry(separator:line(length:35%,stroke:.4pt),gap:2pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:7.84pt,top-edge:7.84pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt)
  let full(c,font:zh-serif,fs:size,weight:"regular",where:left,gap:lead,stick:false)=block(
    width:100%,above:gap,below:gap,sticky:stick,align(where,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(5pt,pitch - fs),spacing:lead,justify:where==left)
      c
    }))
  full([#meta.title#if not meta.is_blind and (g("funding")!="" or has("acknowledgements")){super(text("*"))}#if notes.len()>0{footnote(numbering:_=>[],text(font:zh-kai,notes.join(linebreak())))}],
    font:zh-serif,fs:20.4pt,weight:"bold",where:center,gap:pitch,stick:true)
  counter(footnote).update(0)
  if g("subtitle")!=""{full([——#g("subtitle")],fs:14pt,where:center,gap:8pt,stick:true)}
  if authors.len()>0{full(authors.map(a=>a.name).join("　"),font:zh-kai,fs:11.76pt,where:right,gap:12pt,stick:true)}
  if has("abstract") or meta.keywords_list.len()>0{
    block(width:100%,above:lead,below:pitch,fill:luma(90%),radius:10pt,inset:12pt,{
      set text(font:zh-kai,size:8.82pt,top-edge:8.82pt,bottom-edge:0pt)
      set par(first-line-indent:(amount:2em,all:true),leading:7.12pt,spacing:7.12pt,justify:true)
      if has("abstract"){[摘要：#s("abstract")];parbreak()}
      if meta.keywords_list.len()>0{[关键词：#meta.keywords_list.join("　")]}
    })
  }
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.6em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-serif,size:8.8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure:set text(size:9pt)
  show figure:set block(above:lead,below:lead)
  set table(stroke:.4pt)
  show table.cell:set text(font:zh-serif,size:8.8pt,top-edge:8.8pt,bottom-edge:0pt)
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
        let cells=hfields.remove("children").map(cell=>{
          if cell.func()==table.cell{
            let cf=cell.fields()
            let body=cf.remove("body")
            cf.insert("stroke",.4pt)
            table.cell(..cf,body)
          }else{table.cell(stroke:.4pt,cell)}
        })
        let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
        let anchor=label("ier-table-start-"+str(no))
        let continuation=context{
          let first=query(anchor).at(0,default:none)
          if first!=none and here().page()>first.location().page(){
            block(width:100%,align(center,text(font:zh-serif,size:8.8pt)[续表#no]))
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
  if has("appendix"){{
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
  if not other-style {for e in slots.bib_entries{if e.at("target",default:none)!=none{[#metadata(none)#label(e.target)]}}}
  let manual-bib=slots.at("bib_manual",default:none)
  if other-style and (manual-bib not in (none,[],[ ],"") or slots.bib_entries.len()>0) {
    parbreak()
    slots.at("bibliography",default:none)
  } else if not other-style and manual-bib not in (none,[],[ ],"") {
    let bib-lang = meta.at("lang", default: "zh-CN")
    let review-note = if bib-lang in ("zh-TW", "zh-HK", "zh-Hant") { [手錄文獻只在完整核對稿中顯示，不屬於正式投稿正文；該刊依注釋體例排引文。] }
      else if bib-lang.starts-with("zh") { [手录文献只在完整核对稿中显示，不属于正式投稿正文；该刊依注释体例排引文。] }
      else { [Handwritten references are shown only in the complete checking copy, not in the note-style submission.] }
    block(width: 100%, above: 6pt, below: 6pt, review-note)
    if meta.at("output_part", default: "complete") == "complete" { slots.at("bib_manual", default: none) }
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    if g("title_en")!=""{full(g("title_en"),font:latin-serif,fs:10.8pt,weight:"bold",where:left,gap:pitch,stick:true)}
    let en-names=authors.map(a=>a.at("name_en",default:"")).filter(x=>x not in (none,""))
    if en-names.len()>0{full(en-names.join(", "),font:latin-serif,fs:10.3pt,where:left,stick:true)}
    if has("abstract-en"){full([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,fs:9.6pt)}
    if meta.keywords_en_list.len()>0{full([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,fs:9.6pt)}
  }
}
