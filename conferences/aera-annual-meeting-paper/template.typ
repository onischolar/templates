#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let keyword-notice(en,zh,tw)=block(width:100%,above:6pt,text(style:"italic",if meta.at("lang",default:"en-US") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.at("lang_code",default:"en")=="zh"{zh}else{en}))
  let keyword-values=(meta.keywords_list+meta.keywords_en_list).dedup()
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], (), [ ])
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let aff(a) = a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup().join("; ")
  let title = g("title")
  let sect(c,k) = if has(s(k)) {heading(numbering:none,c);s(k)}
  let refs(size:12pt,lead:3pt,gap:3pt,hang:.5in) = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(numbering:none)[References]
      set text(size:size)
      slots.at("bib_manual",default:none)
      if slots.at("bib_entries",default:()).len()>0 {
        oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:hang,leading:lead,entry-spacing:gap)
      }
    }
  }
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show raw.where(block:true):oni-raw-block
  let mode=g("output_part",d:"manuscript")
  let named = not meta.is_blind and (mode in ("final","manuscript","complete"))
  let authors=if named{meta.authors}else{()}
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:if mode=="abstract"{none}else{"1"},number-align:top+right)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  show heading.where(level:1):set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):h=>align(left,strong(h.body))
  show heading.where(level:2):set block(width:100%,above:10pt,below:5pt,sticky:true)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):h=>emph([#h.body. ])
  show heading.where(level:4):h=>emph([#h.body. ])
  show heading.where(level:5):h=>emph([#h.body. ])
  let fnum(f) = counter(figure.where(kind:f.kind)).at(f.location()).first()
  let dest(k,n) = label("conference-display-"+(if k==table{"table"}else{"image"})+"-"+str(n))
  show ref: r=>context {
    let f=r.element
    if f!=none and f.func()==figure and f.kind in (image,table) and query(<conference-deferred>).any(x=>x.value.origin==f.location()) {
      let name=if r.supplement==auto{f.supplement}else{r.supplement}
      link(dest(f.kind,numbering(f.numbering,fnum(f))),[#if name!=none{[#name ]}#numbering(f.numbering,fnum(f))])
    }else{r}
  }
  let mark(f)=context {
    let p=oni-parts(f)
    if p==none{return f}
    let n=fnum(f)
    if mode!="manuscript"{block(width:100%,above:6pt,below:6pt,align(center,link(dest(f.kind,numbering(f.numbering,n)),[Insert #f.supplement #numbering(f.numbering,n) about here])))}
    [#metadata((origin:f.location(),kind:f.kind,n:n,lab:numbering(f.numbering,n),body:p.body,title:p.title,translated:p.translated,note:p.note,supplement:f.supplement))<conference-deferred>]
  }
  let deferred(k)=context {
    for item in query(<conference-deferred>).map(x=>x.value).filter(x=>x.kind==k) {
      pagebreak(weak:true)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
      [#metadata(none)#dest(k,item.lab)]
      let caption()={
        if item.title!=none{
          block(width:100%,below:6pt,sticky:k==table,strong([#item.supplement #item.lab. #item.title]))
        }
      }
      if k==table{caption()}
      item.body
      if k==image{v(6pt);caption()}
      if item.translated!=none{block(above:6pt,item.translated)}
      if item.note!=none{block(above:6pt,item.note)}
    }
  }

  if mode!="abstract" and has(title){block(width:100%,below:12pt,sticky:true,align(center,strong(title)))}
  if named{
    for a in authors{
      block(width:100%,align(center,[#a.name#if has(aff(a)){[, #aff(a)]}#if has(a.at("email",default:"")){[, #a.email]}]))
    }
  }
  if mode in ("complete","abstract","final") and has(s("abstract")){
    if mode!="abstract" { heading(numbering:none)[Abstract] }
    s("abstract")
  }
  if mode in ("manuscript","session") and (keyword-values.len()>0 or has(s("abstract"))){
    keyword-notice("Abstract and keywords are entered separately in the submission portal. Select “Abstract for submission portal” to export them.","摘要和关键词在投稿系统另填。请选择“独立摘要（系统填写）”导出。","摘要和關鍵詞在投稿系統另填。請選擇「獨立摘要（系統填寫）」匯出。")
  }
  if mode=="final" and keyword-values.len()>0 {keyword-notice("Keywords are entered separately in the submission portal. Select “Abstract for submission portal” to export them.","关键词在投稿系统另填。请选择“独立摘要（系统填写）”导出。","關鍵詞在投稿系統另填。請選擇「獨立摘要（系統填寫）」匯出。")}
  if mode in ("complete","abstract") and keyword-values.len()>0{block([#strong[Keywords:] #keyword-values.join(", ")])}
  if mode=="abstract"{
    let omitted=("body","appendix","figures","tables","objectives","framework","methods","evidence","results","significance").any(k=>has(s(k)))
    if omitted {
      keyword-notice("The portal abstract does not include the main paper or its figures, tables and appendix. Select “Complete checking copy” to export them.", "系统摘要不包含全文、图表或附录。请选择“完整核对稿”导出。", "系統摘要不包含全文、圖表或附錄。請選擇「完整核對稿」匯出。")
    }
    if has(s("bibliography")) or has(s("bib_manual")) {
      keyword-notice("The portal abstract has no separate reference list. Select “Complete checking copy” to export the references.", "系统摘要没有独立参考文献栏目。请选择“完整核对稿”导出文献。", "系統摘要沒有獨立參考文獻欄目。請選擇「完整核對稿」匯出文獻。")
    }
  }else{
    {
      show figure.where(kind:image):set figure(alt:"Figure supplied at the end.")
      show figure.where(kind:table):set figure(alt:"Table supplied at the end.")
      show figure.where(kind:image):mark
      show figure.where(kind:table):mark
      if mode=="session"{
        sect("Objectives","objectives")
        sect("Overview of presentations","session-overview")
        sect("Scholarly significance","significance")
        sect("Session structure","session-structure")
        sect("Presentation summaries","presentation-summaries")
      }else{
        sect("Objectives or Purposes","objectives")
        sect("Perspective or Theoretical Framework","framework")
        sect("Methods or Modes of Inquiry","methods")
        sect("Data Sources or Evidence","evidence")
        sect("Results and Conclusions","results")
        sect("Scientific or Scholarly Significance","significance")
      }
      if has(s("body")){oni-run-in-headings(s("body"),levels:(3,4,5))}
      if has(s("appendix")){ context {
        let saved-headings = counter(heading).get()
        let saved-images = counter(figure.where(kind: image)).get().first()
        let saved-tables = counter(figure.where(kind: table)).get().first()
        let saved-equations = counter(math.equation).get().first()
        let ap=s("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        let count=calc.max(1,cuts.len())
        for i in range(count){
          pagebreak(weak:true)
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{cuts.at(i)}
          let stop=cuts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          {
            set figure(numbering:n=>numbering("A1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
            set heading(numbering:none)
            show heading.where(level:1):h=>block(width:100%,above:12pt,below:8pt,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
            if cuts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
        counter(figure.where(kind: image)).update(saved-images)
        counter(figure.where(kind: table)).update(saved-tables)
        counter(math.equation).update(saved-equations)
        counter(heading).update(saved-headings)
      } }

    }
    if named{
      sect("Acknowledgments","acknowledgements")
      sect("Funding","funding")
      sect("Author Contributions","author-contributions")
      sect("Conflicts of Interest","conflicts")
    }
    refs(size:12pt,lead:15.6pt,gap:15.6pt)
    deferred(table)
    deferred(image)
    if has(s("tables")){sect("Tables","tables")}
    if has(s("figures")){sect("Figures","figures")}
  }
}
