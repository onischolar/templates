#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ])
  let h(t)=block(above:10pt,below:5pt,sticky:true,width:100%,text(weight:"bold",t))
  set heading(numbering:"1.1")
  show heading:set block(above:9pt,below:5pt,sticky:true)
  show heading:set text(size:11pt,weight:"bold")
  set figure(gap:6pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(leading:4pt,spacing:4pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:4pt,spacing:4pt)
  let bib()=if has(s("bib_manual")) or has(s("bibliography")) or slots.at("bib_entries",default:()).len() > 0{render-bib(slots.bibliography,size:10pt,leading:4pt,entry-spacing:5pt)}

  set document(title:if has(get("title")){get("title")}else{"データマネジメントプラン（DMP）"},author:())
  set page(paper:"a4",flipped:true,margin:15mm,numbering:"1")
  set text(font:zh-serif,lang:"ja",size:11pt,top-edge:11pt,bottom-edge:0pt)
  set par(leading:7pt,spacing:7pt,first-line-indent:0pt)
  align(center,text(font:zh-sans,weight:"bold",size:16pt,[科学研究費助成事業データマネジメントプラン（DMP）]))
  if has(get("title")){align(center,text(size:13pt,get("title")))}
  h([1. DMP作成・更新情報])
  grid(columns:(1fr,2fr,1fr,2fr),align:left+top,gutter:5pt,
    [DMP作成年月日],get("created"),[DMP最終更新年月日],get("updated"))
  h([2. 研究課題情報])
  [研究課題番号：#get("project_number")]
  h([3. 担当者情報])
  text(size:9pt)[本計画書内通し番号・氏名・所属・役職・研究者番号・連絡先。研究代表者、研究分担者、研究データの取得者又は収集者、研究開発データの管理責任者を明記。]
  if has(s("research-team")){s("research-team")}else if meta.at("authors",default:()).len() > 0{
    for a in meta.authors{[ #a.at("name",default:"") #linebreak() ]}
  }
  h([4. 研究データ情報])
  h([研究データの名称、概要、取得者又は収集者、管理者])
  s("dataset-description")
  h([機微情報がある場合の取り扱い方針、研究データの公開・提供方針と詳細、公開・提供場所（URL、DOI）、公開日（予定日）])
  s("data-access")
  s("body")
  bib()
  if has(s("appendix")){h([付録]);s("appendix")}
}
