#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let title=meta.title
  let lead=15.6pt
  let hide-body=mode in ("tables","figures","figure-legends")
  set document(title:title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set text(font:("Times New Roman",)+latin-serif,lang:meta.lang_code,size:12pt,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
  set heading(numbering:(..args)=>if g("heading_numbering",d:"none")=="numbered" and args.pos().len()<=2{numbering("1.1",..args.pos())}else{none})
  show heading:set block(width:100%,above:21.6pt,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"normal")
  show heading.where(level:5):set text(size:11pt,weight:"regular",style:"italic")
  show quote.where(block:true):set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show raw.where(block:true):oni-raw-block
  set table(align:left+top,inset:(x:4pt,y:4pt),stroke:(x,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{(top:none,bottom:none)})
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set figure(gap:6pt)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.where(kind:table):set figure.caption(position:top)
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)")
  let label-field(k,v)=if has(v){block(width:100%,[#strong(k+":") #v])}
  let sec(label,k)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let title-block(t:title)=if has(t){block(width:100%,sticky:true,below:lead,strong(t))}
  let notice(en,zh,tw)={
    let lng=meta.at("lang",default:"en-US")
    block(width:100%,above:lead,below:lead,text(style:"italic",if lng in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  }
  let cois()=if named{
    if has(s("competing-interests")){sec("Competing interests","competing-interests")}
    else if g("conflict_status",d:"unspecified")=="none"{
      heading(numbering:none)[Competing interests]
      [The author(s) declare none.]
      parbreak()
    }
  }
  let people()=if named{
    for a in authors{
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).dedup()
      block(width:100%,sticky:true,a.name)
      if units.len()>0{block(width:100%,units.join("; "))}
    }
    let contacts=authors.filter(a=>a.at("corresponding",default:false))
    if contacts.len()==0{contacts=authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
    if contacts.len()>0{
      block(width:100%,strong[Address for correspondence])
      for a in contacts{
        block(width:100%,a.name)
        for v in (a.at("address",default:""),a.at("email",default:"")){if has(v){block(width:100%,v)}}
      }
    }
  }
  let abstract()={
    sec("Abstract","abstract")
    if meta.keywords_list.len()>0{
      block(width:100%,above:lead,below:lead,[#emph[Keywords:] #meta.keywords_list.join(", ")])
    }
  }
  let private()=if named{
    sec("Author contributions","author-contributions")
    sec("Funding","funding")
    sec("Ethical approval","ethics")
    sec("Data availability","data-availability")
  }else{
    sec("Ethical approval","ethics-blind")
    sec("Data availability","data-availability-blind")
  }
  let titlepage()={
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    if has(g("short_title")){block(width:100%,g("short_title"))}
    if has(title){block(width:100%,below:1.8pt,sticky:true,strong(if named and has(s("acknowledgements")){[#title#super("*")]}else{title}))}
    if named{
      for a in authors{
        let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).dedup()
        block(width:100%,a.name)
        if units.len()>0{block(width:100%,units.join("; "))}
      }
      if has(s("acknowledgements")){block(width:100%,[#super("*") #s("acknowledgements")])}
      let contacts=authors.filter(a=>a.at("corresponding",default:false) or has(a.at("email",default:"")))
      if contacts.len()>0{
        block(width:100%,strong[Address for correspondence])
        for a in contacts{
          block(width:100%,a.name)
          for v in (a.at("address",default:""),a.at("email",default:"")){if has(v){block(width:100%,v)}}
        }
      }
      cois()
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let note-counter=counter("q-endnote")
  let endnote(f)=context{
    note-counter.step()
    context{
      let n=note-counter.get().first()
      [#metadata((n:n,body:f.body))<q-endnote>#link(label("q-end-"+str(n)),super(str(n)))]
    }
  }
  let print-notes()=context{
    let ns=query(<q-endnote>).map(x=>x.value)
    if ns.len()>0 or has(s("notes")){
      pagebreak(weak:true)
      heading(numbering:none)[Footnotes]
      for x in ns{block(width:100%,[#metadata(none)#label("q-end-"+str(x.n))#super(str(x.n)) #x.body])}
      s("notes")
    }
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:endnote
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context{block(width:100%,sticky:true,[Appendix #numbering("A",counter(heading).at(h.location()).first())#if h.body!=[Appendix]{[. #h.body]}])}
    }
    let nfmt(n)=[#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering:nfmt)
    set math.equation(numbering:n=>[(#nfmt(n))])
    let content=s("appendix")
    let nodes=content.fields().at("children",default:(content,))
    if not nodes.any(h=>h.func()==heading and (h.fields().at("level",default:auto)==1 or (h.fields().at("level",default:auto)==auto and h.fields().at("depth",default:1)==1))){heading[Appendix]}
    content
  }
  let collect(f,k:none,hidden:false)=context{
    let p=oni-parts(f)
    if p==none{return if hidden{[]}else{f}}
    if k!=none and f.kind!=k{return []}
    let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
    let number=numbering(f.numbering,n)
    pdf.artifact([#metadata((kind:f.kind,n:number,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes,raw:false))<q-art-item>])
    if not hidden{block(width:100%,above:lead,below:lead,align(left,[#"<Insert "#f.supplement #number about here#">"]))}
  }
  let bare(t,hidden:false)={
    let fields=t.fields()
    let cells=fields.remove("children")
    if "label" in fields{let _=fields.remove("label")}
    pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:table(..fields,..cells),title:none,translated:none,note:none,footnotes:none,raw:true))<q-art-item>])
    if not hidden{pdf.artifact(block(width:100%,above:lead,below:lead,[#"<Insert uncaptioned table about here>"]))}
  }
  let capture(k)={
    {
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show quote:_=>[]
      show raw:_=>[]
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<q-hidden-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):f=>collect(f,k:k,hidden:true)
      show table:t=>if k==none or k==table{bare(t,hidden:true)}else{[]}
      pdf.artifact({s("body");s("tables");s("figures");appendix()})
    }
  }
  let table-note=counter("q-table-note")
  let render-art(k,legends:false,no-caption:false)=context{
    let all=query(<q-art-item>).map(r=>r.value).filter(r=>k==none or r.kind==k)
    for (i,r) in all.enumerate(){
      if not legends and (not hide-body or i>0){pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      let cap()=if not r.raw and r.title!=none{
        block(width:100%,sticky:r.kind==table,below:4pt,[#r.supplement #r.n. #if r.kind==table{emph(r.title)}else{r.title}])
      }
      if legends{cap();if r.note!=none{r.note};parbreak()}
      else{
        if r.kind==table and not no-caption{cap()}
        if r.kind==table{
          {
            table-note.update(0)
            show footnote:f=>context{
              table-note.step()
              context{let n=table-note.get().first();[#metadata((item:i,n:n,body:f.body))<q-table-note>#super(str(n))]}
            }
            r.body
          }
          context{
            for n in query(<q-table-note>).map(x=>x.value).filter(x=>x.item==i){
              block(width:100%,above:4pt,[#super(str(n.n)) #n.body])
            }
          }
        }else{r.body}
        if r.kind==image and not no-caption{cap()}
        if r.translated!=none and not no-caption{block(width:100%,above:4pt,r.translated)}
        if r.note!=none and not no-caption{block(width:100%,above:4pt,r.note)}
        if r.footnotes!=none{r.footnotes}
      }
    }
  }
  let deferred=mode in ("manuscript","accepted")
  if mode=="title"{titlepage()}
  else if mode=="cover"{title-block(t:[Cover letter]);title-block();if named{people()};s("cover-letter")}
  else if mode=="highlights"{title-block(t:[Highlights]);s("highlights")}
  else if mode=="supplement"{title-block(t:[Supplementary material]);title-block();s("supplement");refs()}
  else if hide-body{
    let k=if mode=="tables"{table}else{image}
    title-block(t:if mode=="tables"{[Tables]}else if mode=="figures"{[Figures]}else{[Figure legends]})
    capture(k)
    render-art(k,legends:mode=="figure-legends",no-caption:mode=="figures")
    {
      show figure.where(kind:image).or(figure.where(kind:table)):_=>[]
      show table:_=>[]
      if mode=="tables"{s("tables")}
      else if mode=="figures"{s("figures")}
    }
  }
  else{
    titlepage()
    if has(s("abstract")) or meta.keywords_list.len()>0{pagebreak(weak:true);abstract()}
    if has(s("body")){pagebreak(weak:true)}
    {
      show figure.where(kind:image).or(figure.where(kind:table)):f=>if deferred{collect(f)}else{f}
      show table:t=>if deferred{bare(t)}else{t}
      s("body")
      s("tables")
      s("figures")
      appendix()
    }
    private()
    sec("AI use statement","ai-declaration")
    refs()
    print-notes()
    if deferred{
      if mode=="accepted"{
        notice("The figures and tables are separate files. Select “Figures”, “Tables” or “Figure legends” to export them.","图、表及图注需另交，请选择相应导出文件。","圖、表及圖註須另交，請選擇相應匯出檔案。")
      }else{render-art(table);render-art(image)}
    }
    if has(s("supplement")){
      if mode=="review-copy"{sec("Supplementary material","supplement")}
      else{notice("Supplementary material is submitted separately.","补充材料须另交。","補充資料須另交。")}
    }
    if has(s("highlights")){if mode=="review-copy"{sec("Highlights","highlights")}else{notice("Highlights are a separate file. Select “Highlights” to export them.","研究亮点需另交，请选择“研究亮点”导出。","研究亮點須另交，請選擇「研究亮點」匯出。")}}
    if has(s("cover-letter")) and named{if mode=="review-copy"{sec("Cover letter","cover-letter")}else{notice("Select “Cover letter” to export the separate cover letter.","请选择“投稿信”单独导出投稿信。","請選擇「投稿信」單獨匯出。")}}
  }
}
