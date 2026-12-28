#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let oni-export-notice(en,zh,tw)={
    let lang=meta.at("lang",default:"en-US")
    let code=meta.at("lang_code",default:"en")
    text(style:"italic",if lang in ("zh-TW","zh-HK","zh-Hant"){tw}else if code=="zh"{zh}else{en})
  }
  let localized(en,cn,tw) = {
    let lang=meta.at("lang",default:"en-US")
    if lang in ("zh-TW","zh-HK","zh-Hant"){tw}
    else if meta.at("lang_code",default:"en")=="zh"{cn}
    else{en}
  }
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"complete")
  let named = not meta.is_blind and mode in ("title", "review-copy", "complete", "manuscript",)
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1")
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false,leading:6pt)
  
  set figure(numbering:"1",gap:7pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let field(t,k)=if has(g(k)){block([#strong[#t:] #g(k)])}
  let abstract()={
    sect("Abstract","abstract")
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let identity()={
    title()
    for a in authors{
      let aff=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
      block(strong(a.name))
      for x in (aff.join("; "),a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:"")){if has(x){block(x)}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
        sect("Contact details","contact-details")
    sect("Author note","author-note")
    sect("Acknowledgments","acknowledgements")
    sect("Funding","funding")
    sect("Declaration of conflicting interest","conflicts")
    sect("Ethics approval","ethics")
    sect("Consent to participate","consent-participate")
    sect("Consent for publication","consent-publication")
    sect("Data availability","data-availability")
        sect("Author contributions","author-contributions")
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let mark(f)=context {
    let p=oni-parts(f)
    block(width:100%,above:12pt,below:12pt,align(center,[[#f.supplement #numbering(f.numbering,fnum(f)) about here] #text(style:"italic",localized("The figure is submitted separately. Select “Separate figures (individual index)” under Export file to create it.", "此图需另交，请在“导出文件”中选择“独立图件（可选单件）”生成文件。", "此圖須另行提交，請在「匯出檔案」中選擇「獨立圖件（可選單件）」產生檔案。"))]))
    if p!=none and p.title!=none{block(width:100%,sticky:true,[#strong[#f.supplement #numbering(f.numbering,fnum(f)).] #p.title])}
    if p!=none and p.note!=none{p.note}
  }
  let record(f,extra:"")=context {
    let p=oni-parts(f)
    if p!=none and f.kind==image{
      [#metadata((kind:f.kind,extra:extra,n:numbering(f.numbering,fnum(f)),supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note))<display-export>]
    }
  }
  let appendix(body,export:false)={
    if has(body){
      let pieces=if body.has("children"){body.children}else{(body,)}
      let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,cuts.len())){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let stop=cuts.at(i+1,default:pieces.len())
        counter(heading).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          set figure(numbering:n=>[#letter.#n])
          set math.equation(numbering:n=>[(#letter.#n)])
          set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>if not export{block(width:100%,above:24pt,below:15.6pt,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))}
          if cuts.len()==0 and not export{heading(level:1,[Appendix])}
          pieces.slice(start,stop).join()
        }
      }
    }
  }
  if mode=="title"{
    if named{identity()}else{title()}
    
  }else if mode=="highlights"{
    title()
    sect("Highlights","highlights")
  }else if mode=="graphical-abstract"{
    title()
    sect("Graphical abstract","graphical-abstract")
  }else if mode=="supplement"{
    title()
    sect("Supplementary material","supplement")
    
    if available("supplement"){refs()}
  }else if mode=="displays"{
    let display-note-counter=counter("display-note")
    set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
    show footnote.entry:_=>[]
    show footnote:it=>context {
      display-note-counter.step()
      context {
        let i=display-note-counter.get().first()
        [#metadata((index:i,body:it.body))<display-note>#super(str(i))]
      }
    }
    {
      set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
      show text:_=>[]
      show heading:_=>[]
      show math.equation:_=>[]
      show footnote:_=>[]
      show ref:_=>[]
      show figure.where(kind:image):set figure(alt:"Separate figure.")
      show figure.where(kind:table):set figure(alt:"Separate table.")
      show figure.where(kind:image):record
      show figure.where(kind:table):_=>[]
      s("body")
      {
        show figure.where(kind:image):f=>record(f,extra:"figures")
        s("figures")
      }
      appendix(s("appendix"),export:true)
    }
    context {
      let all=query(<display-export>).map(x=>x.value)
      let selected=calc.max(0,int(calc.floor(g("display_index",d:0))))
      let items=if selected>0{all.slice(calc.min(selected - 1,all.len()),calc.min(selected,all.len()))}else{all}
      for (i,x) in items.enumerate(){
        if i>0{pagebreak(weak:true)}
        set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
        let cap()=if x.title!=none{block(width:100%,above:0pt,below:7pt,sticky:x.kind==table,[#strong[#x.supplement #x.n.] #x.title])}
        if x.kind==table{cap()}
        {
          x.body
        }
        if x.kind==image{v(7pt);cap()}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
      }
      if selected==0 and available("figures"){
        if all.any(x=>x.extra=="figures"){
          show figure.where(kind:image):set figure(alt:"Figure supplied above.")
          show figure.where(kind:image):_=>[]
          s("figures")
        }else{pagebreak(weak:true);s("figures")}
      }
    }
    context {
      let entries=query(<display-note>).map(e=>e.value)
      if entries.len()>0{
        heading(numbering:none)[Figure notes]
        for e in entries{block([#super(str(e.index)) #e.body])}
      }
    }
  }else{
    if named{identity();pagebreak(weak:true)}
    title()
    abstract()
    {
      show ref:r=>context {
        let f=r.element
        if mode=="manuscript" and f!=none and f.func()==figure and f.kind==image{
          [#f.supplement #numbering(f.numbering,fnum(f))]
        }else{r}
      }
      show figure.where(kind:image):set figure(alt:"Figure supplied separately.") if mode=="manuscript"
      
      show figure.where(kind:image):it=>if mode=="manuscript"{mark(it)}else{it}
      
      {
        set heading(numbering:"1.1")
        s("body")
      }
      s("tables")
      s("figures")
      appendix(s("appendix"))
    }

    sect("Declaration of generative AI and AI-assisted technologies in the manuscript preparation process",if not named and available("ai-declaration-blind"){"ai-declaration-blind"}else if available("ai-declaration"){"ai-declaration"}else{"ai-declaration-blind"})
    sect("Data availability","data-availability-blind")
    refs()
    if mode!="manuscript"{
      sect("Highlights","highlights")
      sect("Graphical abstract","graphical-abstract")
      sect("Supplementary material","supplement")
    } else {
      for (key, label, output) in (("highlights", "Highlights", "Separate highlights"), ("graphical-abstract", "Graphical abstract", "Separate graphical abstract"), ("supplement", "Supplementary material", "Separate supplementary material")) {
        if has(s(key)) { block(width:100%, above:6pt, below:6pt, text(style:"italic", localized([#label: Submit this separately. Select “#output” under Export file to create it.], if key=="highlights"{[研究亮点需另交。请在“导出文件”中选择“独立研究亮点”。]}else if key=="graphical-abstract"{[图文摘要需另交。请在“导出文件”中选择“独立图形摘要”。]}else{[补充材料需另交。请在“导出文件”中选择“独立补充材料”。]}, if key=="highlights"{[研究亮點須另交。請在「匯出檔案」中選擇「獨立研究亮點」。]}else if key=="graphical-abstract"{[圖文摘要須另交。請在「匯出檔案」中選擇「獨立圖形摘要」。]}else{[補充材料須另交。請在「匯出檔案」中選擇「獨立補充材料」。]}))) }
      }
    }
  }
  if mode in ("complete","manuscript") and ("ethics","consent-participate","consent-publication","data-availability").any(k=>has(s(k))) {block(width:100%,oni-export-notice("Ethics, consent or data availability statements: Select “Named title page” to export them.","伦理、同意或数据可用性声明：请选择“具名题名页”导出。","倫理、同意或資料可用性聲明：請選擇「具名題名頁」匯出。"))}
}
