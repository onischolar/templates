#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let oni-export-notice(en, zh, tw) = {
    let lang = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    text(style:"italic", if lang in ("zh-TW","zh-HK","zh-Hant") { tw } else if code=="zh" { zh } else { en })
  }
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"complete")
  let named= not meta.is_blind and mode in ("title","review-copy","complete","manuscript")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1")
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false,leading:6pt)
  
  set figure(numbering:"I",gap:7pt)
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
    field("Word count","word_count")
    field("Submission date","submission_date")
    sect("Contact details","contact-details")
    sect("Author note","author-note")
    sect("Acknowledgments","acknowledgements")
    sect("Funding","funding")
    sect("Declaration of conflicting interest","conflicts")
    sect("Ethics approval","ethics")
    sect("Consent to participate","consent-participate")
    sect("Consent for publication","consent-publication")
    sect("Data availability","data-availability")
    sect("Permissions","permissions")
    sect("Author contributions","author-contributions")
    sect("AI disclosure","ai-declaration")
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[Bibliography]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let endnote-counter=counter("submission-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:it=>[]
  show footnote:it=>context {
    endnote-counter.step()
    context {
      let i=endnote-counter.get().first()
      [#metadata((index:i,body:it.body))<submission-endnote>#link(label("submission-endnote-"+str(i)),super(str(i)))]
    }
  }
  let endnotes(include-manual:true)=context {
    let entries=query(<submission-endnote>).map(e=>e.value)
    if entries.len()>0 or (include-manual and available("notes")){
      heading(numbering:none)[Notes]
      for e in entries{
        block(width:100%,[#metadata(none)#label("submission-endnote-"+str(e.index))#super(str(e.index)) #e.body])
      }
      if include-manual and available("notes"){s("notes")}
    }
  }
  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let mark(f)=context {block(width:100%,above:12pt,below:12pt,align(center,[[#f.supplement #numbering(f.numbering,fnum(f)) about here — export from Separate displays]]))}
  let record(f,extra:"")=context {
    let p=oni-parts(f)
    if p!=none{
      [#metadata((kind:f.kind,extra:extra,n:numbering(f.numbering,fnum(f)),supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<display-export>]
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
          set figure(numbering:n=>[#letter#numbering("I",n)])
          set math.equation(numbering:n=>[(#letter#n)])
          show heading.where(level:1):h=>if not export{block(width:100%,above:24pt,below:15.6pt,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))}
          if cuts.len()==0 and not export{heading(level:1,[Appendix])}
          pieces.slice(start,stop).join()
        }
      }
    }
  }
  if mode=="title"{
    if named{identity()}else{title()}
    endnotes(include-manual:false)
  }else if mode=="abstract"{
    title()
    abstract()
    
    endnotes(include-manual:false)
  }else if mode=="supplement"{
    title()
    sect("Supplementary material","supplement")
    endnotes(include-manual:false)
    if available("supplement"){refs()}
  }else if mode=="displays"{
    let bare(t,extra:"")=context{pdf.artifact([#metadata((raw:true,kind:table,extra:extra,body:t))<display-export>])}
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
      show figure.where(kind:table):record
      show table:bare
      s("body")
      {
        show figure.where(kind:image):f=>record(f,extra:"tables")
        show figure.where(kind:table):f=>record(f,extra:"tables")
        show table:t=>bare(t,extra:"tables")
        s("tables")
      }
      {
        show figure.where(kind:image):f=>record(f,extra:"figures")
        show figure.where(kind:table):f=>record(f,extra:"figures")
        show table:t=>bare(t,extra:"figures")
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
        if x.at("raw",default:false){x.body;continue}
        let cap()=if x.title!=none{block(width:100%,above:0pt,below:7pt,sticky:x.kind==table,[#strong[#x.supplement #x.n.] #x.title])}
        if x.kind==table{cap()}
        {
          if x.kind==table {
            counter("display-table-note").update(0)
            show footnote:n=>context{
              counter("display-table-note").step()
              context{
                let j=counter("display-table-note").get().first()
                pdf.artifact([#metadata((owner:i,index:j,body:n.body))<display-table-note>])
                super(str(j))
              }
            }
            x.body
          }else{x.body}
        }
        context for n in query(<display-table-note>).map(m=>m.value).filter(n=>n.owner==i){
          block(width:100%,above:4pt,[#super(str(n.index)) #n.body])
        }
        if x.kind==image{v(7pt);cap()}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        x.footnotes
      }
      for key in ("tables","figures"){
        if selected==0 and available(key){
          if all.any(x=>x.extra==key){
            show figure.where(kind:image):set figure(alt:"Figure supplied above.")
            show figure.where(kind:table):set figure(alt:"Table supplied above.")
            show figure.where(kind:image):_=>[]
            show figure.where(kind:table):_=>[]
            show table:_=>[]
            s(key)
          }else{pagebreak(weak:true);s(key)}
        }
      }
    }
    endnotes(include-manual:false)
  }else{
    if named{identity();pagebreak(weak:true)}
    title()
    abstract()
    {
      show ref:r=>context {
        let f=r.element
        if mode=="manuscript" and f!=none and f.func()==figure and f.kind in (image,table){
          [#f.supplement #numbering(f.numbering,fnum(f))]
        }else{r}
      }
      show figure.where(kind:image):set figure(alt:"Figure supplied separately.") if mode=="manuscript"
      show figure.where(kind:table):set figure(alt:"Table supplied separately.") if mode=="manuscript"
      show figure.where(kind:image):it=>if mode=="manuscript"{mark(it)}else{it}
      show figure.where(kind:table):it=>if mode=="manuscript"{mark(it)}else{it}
      s("body")
      if mode!="manuscript"{s("tables");s("figures")}
      appendix(s("appendix"))
    }
    endnotes()
    refs()
    if mode!="manuscript"{sect("Supplementary material","supplement")}
  }

  // Non-empty sections left out of a submission variant must remain findable.
  let omitted-slot(k)=slots.at(k,default:none) not in (none,"",[],[ ])
  let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",c))

  if meta.at("document_part",default:"complete")=="manuscript" {
    if omitted-slot("supplement") {omission-notice("Supplementary material is not included in this main export. Select Separate supplementary material to view or export it.")}
    if omitted-slot("figures") {omission-notice("The separate Figures section is not included in this main export. Select Separate displays (individual index) to view or export them.")}
    if omitted-slot("tables") {omission-notice("The separate Tables section is not included in this main export. Select Separate displays (individual index) to view or export them.")}
  }
  if mode in ("complete","manuscript") and ("ethics","consent-participate","consent-publication","data-availability","permissions").any(k=>has(s(k))) {block(width:100%,oni-export-notice("Ethics, consent, data availability or permissions statements: Select “Named title page” to export them.","伦理、同意、数据可用性或授权声明：请选择“具名题名页”导出。","倫理、同意、資料可用性或授權聲明：請選擇「具名題名頁」匯出。"))}

}
