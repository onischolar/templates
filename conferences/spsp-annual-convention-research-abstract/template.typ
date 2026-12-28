#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(v) = v not in (none,"",[],[ ],())
  let present(k) = has(s(k))
  let mode = g("document_part",d:"review-copy")
  let full = mode == "review-copy"
  let named = not meta.is_blind and mode in ("title","review-copy", "abstract")
  let authors = if named {meta.authors} else {()}
  set document(title: meta.title, author: authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:none)
  set text(size:12pt,font:latin-serif,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:3.9pt,spacing:9.9pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:14pt,below:6pt,sticky:true)
  set figure(gap:6pt)
  show table.cell:set align(left+top)
  show:oni-figures
  set footnote.entry(separator: if full {line(length:30%,stroke:.5pt)}else{[]})
  show footnote.entry: entry => if full {entry}else{[]}
  let title(c) = if has(c) {block(width:100%,sticky:true,align(center,strong(c)))}
  let notice(en,zh,tw) = block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let field(label,value) = if has(value) {block(width:100%,[*#label:* #value])}
  let info() = {
    if named and authors.len()>0 {
      for a in authors {
        let units = a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
        block(width:100%,sticky:true,align(center,[#a.name#if units.len()>0{[, #units.join("; ")]}]))
      }
    }
  }
  let details() = {
    if ("presentation","keyword_1","keyword_2","research_type","study_count","sample_size","data_collected","analysis_ready","publication_status","research_area","sample_strengths","recruitment_plan").any(k=>has(g(k))) {
      heading(numbering:none)[Research submission details]
      field("Presentation type",g("presentation"))
      field("First keyword",g("keyword_1"))
      field("Second keyword",g("keyword_2"))
      if g("presentation")!="Roundtable unconference" {
        field("Research type",g("research_type"))
        field("Number of studies",g("study_count"))
        field("Total sample",g("sample_size"))
        field("Sample strengths and limitations",g("sample_strengths"))
        field("Data collection complete",g("data_collected"))
        field("Analysis before conference",g("analysis_ready"))
        field("Recruitment plan",g("recruitment_plan"))
        field("Publication status",g("publication_status"))
      }
      field("Research area",g("research_area"))
    }
  }
  if mode=="title" {
    title(meta.title)
    if named {
      heading(numbering:none)[Presenter and co-authors]
      for a in authors {
        field("Name",a.name)
        field("Email",a.at("email",default:""))
        field("Institution",a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup().join("; "))
      }
      field("Presenter",g("presenter"))
      if authors.len()>6 {notice("The submission form lists one presenter and up to five co-authors. Review the author list before submission.","投稿表列一位报告人及最多五位共同作者，提交前请核对署名。","投稿表列一位報告人及最多五位共同作者，提交前請核對署名。")}
      if present("conflicts"){heading(numbering:none)[Conflicts of interest];s("conflicts")}
    }
    return
  }
  if mode!="abstract-text"{title(meta.title)}
  info()
  if full{heading(numbering:none)[Abstract]}
  if not full {
    set figure(alt:"Figure or table in the complete checking copy.")
    show figure: f => context {
      let parts=oni-parts(f)
      let cap=if parts!=none {parts.title}else if f.caption!=none{f.caption.body}else{none}
      notice("Figures and tables are not part of the abstract text field. Select Complete checking copy to view this item.","摘要文字栏不含图表。请选择“完整核对稿”查看该项。","摘要文字欄不含圖表。請選擇「完整核對稿」查看該項。")
      if has(cap){cap;parbreak()}
    }
    show footnote: f => notice("Footnotes are not part of the abstract text field. Select Complete checking copy to view the note.","摘要文字栏不含脚注。请选择“完整核对稿”查看脚注。","摘要文字欄不含腳註。請選擇「完整核對稿」查看腳註。")
    if present("abstract"){s("abstract")}else{s("body")}
  } else {
    if present("abstract"){s("abstract")}else{s("body")}
  }
  if full {
    if present("abstract") and present("body"){heading(numbering:none)[Manuscript text];s("body")}
    if named and present("acknowledgements"){heading(numbering:none)[Acknowledgments];s("acknowledgements")}
    if present("appendix"){heading(numbering:none)[Appendix];s("appendix")}
    if present("bibliography") or present("bib_manual"){
      heading(numbering:none)[References (complete checking copy)]
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:3.9pt,entry-spacing:3.9pt)}else{s("bib_manual")}
    }
  } else {
    if (present("abstract") and present("body")) or present("appendix") or present("bibliography") or present("bib_manual") or present("acknowledgements") {
      notice("Additional manuscript text, references and other material are outside the abstract field. Select Complete checking copy to view them.","正文、文献等附加内容不在摘要文字栏内。请选择“完整核对稿”查看。","正文、文獻等附加內容不在摘要文字欄內。請選擇「完整核對稿」查看。")
    }
  }
  if mode!="abstract-text"{details()}
  if full and present("conflicts"){heading(numbering:none)[Conflicts of interest];s("conflicts")}
}
