#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k)=meta.at(k,default:"")
  let has(k)=s(k) not in (none,[],[ ])
  let en=meta.lang_code=="en"
  let bi(z,e)=if en{e}else{z}
  let font=if en{("Times New Roman",)+latin-serif}else{latin-serif.slice(0,3)+zh-kai}
  let title=m("title")
  set document(title:if title in (none,"",[]){bi("專題研究計畫成果報告","Research Project Results Report")}else{title})
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"I",number-align:center+bottom)
  set text(font:font,size:12pt,lang:meta.lang_code,region:if meta.lang_code=="zh" {"TW"} else {none},top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:5pt,first-line-indent:if en{0pt}else{2em},justify:not en)
  set heading(numbering:"1.1")
  show heading:set text(font:font,size:12pt,weight:"bold")
  show heading:set block(above:10pt,below:5pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  set figure(gap:8pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:10pt)
  let head(x)=heading(level:1,numbering:none,x)
  let section(label,key)=if has(key){head(label);s(key)}
  outline(title:bi([目錄],[Contents]),depth:3)
  if has("abstract") or has("abstract-en") or m("keywords_zh")!="" or m("keywords_en")!=""{
    pagebreak(weak:true)
    if has("abstract") or m("keywords_zh")!=""{
      block(above:6pt,below:8pt,align(center,text(size:14pt,weight:"bold",[中文摘要])))
      block({set text(font:latin-serif.slice(0,3)+zh-kai,lang:"zh",region:"TW");s("abstract")})
      if m("keywords_zh")!=""{block([關鍵詞：#m("keywords_zh")])}
    }
    if has("abstract-en") or m("keywords_en")!=""{
      block(above:16pt,below:8pt,align(center,text(font:("Times New Roman",)+latin-serif,size:14pt,weight:"bold",[Abstract])))
      block({set text(font:("Times New Roman",)+latin-serif,lang:"en");s("abstract-en")})
      if m("keywords_en")!=""{block([Keywords: #m("keywords_en")])}
    }
  }
  pagebreak(weak:true)
  set page(numbering:"1")
  counter(page).update(1)
  section(bi([前言],[Introduction]),"introduction")
  section(bi([研究目的],[Objectives]),"objectives")
  section(bi([文獻探討],[Literature review]),"literature-review")
  section(bi([研究方法],[Research methods]),"methods")
  if has("body"){head(bi([結果與討論],[Results and discussion]));s("body")}
  section(bi([結論與建議],[Conclusion and recommendations]),"conclusion")
  if has("bibliography") or has("bib_manual") or slots.at("bib_entries",default:()).len()>0{
    head(bi([參考文獻],[References]))
    render-bib(slots.bibliography,size:12pt,leading:3pt,entry-spacing:5pt)
  }
  if has("appendix"){
    head(bi([附錄],[Appendices]))
    {set heading(numbering:none);s("appendix")}
  }
}
