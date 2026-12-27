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
  show heading:set text(size:12pt,weight:"bold")
  set figure(gap:6pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(leading:4pt,spacing:4pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:4pt,spacing:4pt)
  let bib()=if has(s("bib_manual")) or has(s("bibliography")) or slots.at("bib_entries",default:()).len() > 0{render-bib(slots.bibliography,size:10pt,leading:4pt,entry-spacing:5pt)}

  let mode=get("form",d:"grad-study")
  let grad=mode.starts-with("grad")
  let kind=if mode.ends-with("personal"){"FORM 2. PERSONAL STATEMENT"}else if mode=="grad-research"{"FORM 4. RESEARCH PROPOSAL"}else{"FORM 3. STUDY PLAN"}
  let korean=meta.lang_code=="ko"
  let online=get("layout",d:"paper")=="online" or not grad
  set document(title:if has(get("title")){get("title")}else{kind},author:())
  set page(paper:"a4",margin:(x:12.7mm,top:19mm,bottom:21mm),numbering:none)
  set text(font:if korean{zh-serif}else{latin-serif},size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt)
  align(center,text(size:20pt,weight:"bold",kind))
  v(8pt)
  let limits=if grad{if online{"6,000 characters in Korean or 17,000 in English"}else{"17,000 characters"}}else{"3,000 characters in Korean or 5,000 in English"}
  block(width:100%,stroke:.5pt,inset:5pt,{
    set text(font:latin-serif,size:10pt,lang:"en",top-edge:10pt,bottom-edge:0pt)
    set par(leading:2pt,spacing:2pt)
    [Instructions: Please type in Korean or in English. The essay must not exceed #limits. Include the following items as appropriate.]
    if mode.ends-with("personal"){
      list([Motivations with which you apply for this program],[Educational background],[Significant experiences you have had],[Persons or events that have had a significant influence on you],[Awards, publications or skills, if applicable],[Other activities, community service or work experiences])
      [Supplementary evidence may be submitted separately.]
    }else if mode=="grad-research"{
      [Research program applicants only.]
      list([Research Topic],[Research Objectives],[Detailed Research Plan],[Research Methodology],[Expected Result of the Research],[Research Timetable])
    }else{
      list([Language Study Plan (Korean/English proficiency before and after arrival)],[Goal of study and detailed Study Plan],[Future Plan after Study])
    }
  })
  v(10pt)
  if mode=="grad-research" and has(get("title")){h(get("title"))}
  s("body")
  bib()
  if not online{
    v(1fr)
    block(width:100%,breakable:false,{
      grid(columns:(1fr,1.3fr,1fr),column-gutter:18pt,align:center+top,
       block(width:100%,stroke:(bottom:.5pt),inset:(bottom:5pt),get("date")),
       block(width:100%,stroke:(bottom:.5pt),inset:(bottom:5pt),get("applicant")),
       block(width:100%,stroke:(bottom:.5pt),inset:(bottom:5pt),v(12pt)),
       [Date (yyyy-mm-dd)],[Applicant’s Full Name],[Signature])
    })
  }
}
