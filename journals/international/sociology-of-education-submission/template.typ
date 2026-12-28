#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let keyword-notice(en,zh,tw)=block(width:100%,above:6pt,text(style:"italic",if meta.at("lang",default:"en-US") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.at("lang_code",default:"en")=="zh"{zh}else{en}))
  let keyword-values=(meta.keywords_list+meta.keywords_en_list).dedup()
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("title","review-copy","cover","manuscript")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:7pt,justify:false)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)",number-align:right)
  show raw.where(block:true):oni-raw-block
  let title(note:none)=if has(meta.title){
    block(width:100%,below:15.6pt,sticky:true,align(center,[#strong(meta.title)#if note!=none{note}]))
  }
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let field(t,k)=if has(g(k)){block([#strong[#t:] #g(k)])}
  let aff(a)=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).join("; ")
  let abstract()={
    title()
    if available("abstract"){s("abstract");parbreak()}
    if keyword-values.len()>0{block([#emph[Keywords:] #keyword-values.join("; ")])}
  }
  let title-page()={
    title()
    for a in authors{
      block(width:100%,align(center,{
        set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
        strong(a.name)
        if has(aff(a)){linebreak();aff(a)}
      }))
    }
    for a in authors{
      if a.at("corresponding",default:false) or authors.len()==1{
        block([Corresponding author: #a.name])
        for x in (a.at("address",default:""),a.at("email",default:"")){if has(x){block(x)}}
      }
    }
    if authors.len()>1 and not authors.any(a=>a.at("corresponding",default:false)){
      let a=authors.first()
      let contact=(a.at("address",default:""),a.at("email",default:"")).filter(has)
      if contact.len()>0{block([Contact: #a.name]);block(contact.join("; "))}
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
    sect("AI disclosure","ai-declaration")
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[REFERENCES]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let endnote-counter=counter("manuscript-note")
  let collect-note(it)=context {
    endnote-counter.step()
    context {
      let i=endnote-counter.get().first()
      [#metadata((index:i,body:it.body,origin:it.location()))<manuscript-note>#link(label("note-"+str(i)),super(str(i)))]
    }
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>context {
    if not query(<manuscript-note>).any(x=>x.value.origin==e.note.location()){e}
  }
  let endnotes()=context {
    let entries=query(<manuscript-note>).map(e=>e.value)
    if entries.len()>0 or available("notes"){
      pagebreak(weak:true)
      heading(numbering:none)[ENDNOTES]
      for e in entries{block(width:100%,[#metadata(none)#label("note-"+str(e.index))#super(str(e.index)) #e.body])}
      if available("notes"){s("notes")}
    }
  }
  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let dest(k,n)=label("display-"+(if k==table{"table"}else{"figure"})+"-"+str(n))
  show ref:r=>context {
    let f=r.element
    if f!=none and f.func()==figure and f.kind in (image,table) and query(<deferred-display>).any(x=>x.value.origin==f.location()){
      let n=numbering(f.numbering,fnum(f))
      let name=if r.supplement==auto{f.supplement}else{r.supplement}
      link(dest(f.kind,n),[#if name!=none{[#name ]}#n])
    }else{r}
  }
  let mark(f,extra:"")=context {
    let p=oni-parts(f)
    if p==none{return f}
    let n=numbering(f.numbering,fnum(f))
    if extra==""{block(width:100%,above:12pt,below:12pt,align(center,link(dest(f.kind,n),[#f.supplement #n About Here])))}
    [#metadata((origin:f.location(),kind:f.kind,n:n,extra:extra,body:p.body,title:p.title,translated:p.translated,note:p.note,supplement:f.supplement))<deferred-display>]
  }
  let deferred(k)=context {
    let all=query(<deferred-display>).map(x=>x.value).filter(x=>x.kind==k)
    for x in all{
      pagebreak(weak:true)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      [#metadata(none)#dest(k,x.n)]
      let cap()=if x.title!=none{block(width:100%,below:7pt,sticky:k==table,[#strong[#x.supplement #x.n.] #x.title])}
      if k==table{cap()}
      counter(footnote).update(0)
      set footnote(numbering:"a")
      x.body
      if k==image{v(7pt);cap()}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(above:5pt,x.note)}
    }
    let key=if k==table{"tables"}else{"figures"}
    if available(key){
      if all.any(x=>x.extra==key){
        show figure.where(kind:image):set figure(alt:"Figure supplied above.")
        show figure.where(kind:table):set figure(alt:"Table supplied above.")
        show figure.where(kind:image):_=>[]
        show figure.where(kind:table):_=>[]
        s(key)
      }else{pagebreak(weak:true);s(key)}
    }
  }
  let appendix()={
    let body=s("appendix")
    if has(body){
      let pieces=if body.has("children"){body.children}else{(body,)}
      let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,cuts.len())){
        pagebreak(weak:true)
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let stop=cuts.at(i+1,default:pieces.len())
        counter(heading).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          show footnote:collect-note
          set figure(numbering:n=>[#letter#n])
          set math.equation(numbering:n=>[(#letter#n)])
          set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:24pt,below:15.6pt,sticky:true,strong([Appendix #letter#if cuts.len()>0 and has(h.body){[. #h.body]}]))
          if cuts.len()==0{heading(level:1,[Appendix])}
          pieces.slice(start,stop).join()
        }
      }
    }
  }
  if mode=="title"{
    if named{title-page()}else{title()}
  }else if mode=="abstract"{
    abstract()
  }else if mode=="cover"{
    title()
    if named{s("cover-letter")}
  }else if mode=="supplement"{
    title()
    sect("Supplementary material","supplement")
    if available("supplement"){refs()}
  }else{
    if named{title-page();pagebreak(weak:true)}
    if mode=="review-copy" and (available("abstract") or keyword-values.len()>0){abstract();pagebreak(weak:true)}
    {

      title()
      {
        show footnote:collect-note
        show figure.where(kind:image):set figure(alt:"Figure supplied at the end.")
        show figure.where(kind:table):set figure(alt:"Table supplied at the end.")
        show figure.where(kind:image):mark
        show figure.where(kind:table):mark
        s("body")
      }
      {
        show text:_=>[]
        show heading:_=>[]
        show footnote:_=>[]
        show figure.where(kind:image):set figure(alt:"Figure supplied at the end.")
        show figure.where(kind:table):set figure(alt:"Table supplied at the end.")
        {
          show figure.where(kind:image):f=>mark(f,extra:"tables")
          show figure.where(kind:table):f=>mark(f,extra:"tables")
          s("tables")
        }
        {
          show figure.where(kind:image):f=>mark(f,extra:"figures")
          show figure.where(kind:table):f=>mark(f,extra:"figures")
          s("figures")
        }
      }
      sect("Research Ethics","ethics-blind")
      endnotes()
      refs()
      deferred(table)
      deferred(image)
      appendix()
      if mode=="review-copy"{sect("Supplementary material","supplement")}
      // Non-empty sections left out of a submission variant must remain findable.
      let omitted-slot(k)=slots.at(k,default:none) not in (none,"",[],[ ])
      let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",c))
      if meta.at("document_part",default:"manuscript")=="manuscript" {
        if omitted-slot("abstract") or keyword-values.len()>0 {keyword-notice("Abstract and keywords: Select “Separate abstract” to export them separately.","摘要和关键词需另交，请选择“独立摘要”导出。","摘要與關鍵詞須另行提交，請選擇「獨立摘要」匯出。")}
        if omitted-slot("supplement") {omission-notice("Supplementary material is not included in this main export. Select Separate supplementary material to view or export it.")}
      }
    }
  }

}
