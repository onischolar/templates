#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let keyword-notice(en,zh,tw)=block(width:100%,above:6pt,text(style:"italic",if meta.at("lang",default:"en-US") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.at("lang_code",default:"en")=="zh"{zh}else{en}))
  let keyword-values=(meta.keywords_list+meta.keywords_en_list).dedup()
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let output=g("output",d:"paper")
  let info=output=="metadata"
  let camera-ready=output=="camera-ready"
  let design=g("meeting",d:"iced")=="design"
  let named=info and not meta.is_blind
  let face=("Times New Roman",)+latin-serif
  let sans=("Trebuchet MS",)+latin-sans
  let blue=if design{rgb("#305c89")}else{rgb("#2d4b86")}
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:25mm,numbering:none,header:if info{none}else{context if counter(page).get().first()==1{
    set text(font:sans,size:10pt,fill:blue)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    move(dy:12pt,{
      let year=g("conference_year")
      let vol=g("proceedings_volume")
      let meeting=if design {"DESIGN"} else {"ICED"}
      strong([Proceedings of the Design Society#if has(vol){[, Volume #vol]}: #meeting#if has(year){[ #year]}])
      if has(g("publication_doi")){linebreak();g("publication_doi")}
    })
  }})
  set text(font:face,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:3pt,spacing:3pt)
  set heading(numbering:"1.1.")
  show heading:set text(font:sans,fill:blue,size:14pt,weight:"bold")
  show heading:set block(above:12pt,below:3pt,sticky:true)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(numbering:none):set text(size:12pt,weight:"bold",style:"normal")
  set figure(gap:6pt)
  show figure:set block(above:if design{12pt}else{9pt})
  show figure.caption:set text(font:sans,size:10pt,fill:blue,weight:"bold")
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption.where(position:top):set block(sticky:true,below:if design{3pt}else{6pt})
  show figure.caption.where(position:bottom):set block(above:3pt,below:if design{6pt}else{9pt})
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show table:set text(size:10pt)
  show table.cell:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  set table(inset:(x:5pt,y:2pt))
  show table.header:set text(weight:"bold")
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  if info {
    heading(numbering:none)[Submission metadata]
    text(size:18pt,font:sans,weight:"bold",meta.title)
    if named {for a in meta.authors {block([#a.name — #a.at("affiliation",default:"")])}}
    if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract")}
    if keyword-values.len()>0{parbreak();block([Keywords: #keyword-values.join("; ")])}
  }else{
    v(80pt)
    block(width:100%,below:28pt,text(font:sans,size:18pt,weight:"bold",fill:blue,meta.title))
    block(width:100%,height:if design{201pt}else{241pt},stroke:(top:2.25pt+blue,bottom:2.25pt+blue),fill:if design{none}else{rgb("#f5f5ff")},align(center+horizon,text(font:sans,size:10pt,fill:blue,if design{[Metadata placeholder]}else{[Metadata placeholder#linebreak() (please do not edit or delete)]})))
    if has(s("abstract")) or keyword-values.len()>0 {keyword-notice("Abstract and keywords are added from the submission metadata. Select “Submission metadata” to export them separately.","摘要和关键词从投稿元数据加入。请选择“投稿信息”导出。","摘要與關鍵詞從投稿中繼資料加入。請選擇「投稿資訊」匯出。")}
    slots.body
    if camera-ready and not meta.is_blind and has(s("acknowledgements")) {heading(numbering:none)[Acknowledgement];s("acknowledgements")}
    if has(s("bib_manual")) or has(s("bibliography")){
      heading(numbering:none)[References]
      if has(s("bibliography")) {render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:2pt)}
      else if has(s("bib_manual")) {render-bib(s("bib_manual"),size:10pt,leading:2pt,entry-spacing:2pt)}
    }
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context block(sticky:true,above:12pt,below:3pt,text(font:sans,fill:blue,weight:"bold",size:12pt,[Appendix #numbering("A",counter(heading).at(h.location()).first()) #h.body]))
      s("appendix")
    }
  }
}
