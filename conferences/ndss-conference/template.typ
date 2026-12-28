#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("ethics-considerations", "anonymous-ethics-considerations"),) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  let oni-export-notice(en,zh,tw)={
    let lang=meta.at("lang",default:"en-US")
    let code=meta.at("lang_code",default:"en")
    text(style:"italic",if lang in ("zh-TW","zh-HK","zh-Hant"){tw}else if code=="zh"{zh}else{en})
  }
  show:oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let width=522pt
  let gutter=18pt
  let height=666pt
  let folio=context {
    let n=counter(page).get().first()
    if n>1{align(center,text(size:10pt,str(n)))}
  }
  let setup=(width:612pt,height:792pt,margin:(x:45pt,top:54pt,bottom:72pt),
    header:none,footer:folio,footer-descent:52%,numbering:none)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..setup,columns:2)
  set columns(gutter:gutter)
  set text(font:latin-serif,lang:"en",size:10pt,top-edge:.8em,bottom-edge:-.2em,hyphenate:true)
  set par(justify:true,leading:2pt,spacing:2pt,first-line-indent:(amount:10pt,all:true))
  let nums=(..a)=>{
    let n=a.pos()
    if n.len()==1{numbering("I.",n.last())}
    else if n.len()==2{numbering("A.",n.last())}
    else if n.len()==3{numbering("1)",n.last())}
    else{numbering("a)",n.last())}
  }
  set heading(numbering:nums)
  let caps(c)={show regex("[a-z]+"):x=>text(size:.8em,upper(x.text));c}
  let titled(h)=context{
    if h.numbering!=none{[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]}else{h.body}
  }
  show heading.where(depth:1):h=>block(width:100%,sticky:true,above:7pt,below:3pt,{
    set par(first-line-indent:0pt)
    align(center,text(size:10pt,weight:"regular",caps(titled(h))))
  })
  show heading.where(depth:2):h=>block(sticky:true,above:7pt,below:3pt,{
    set par(first-line-indent:0pt)
    text(size:10pt,style:"italic",weight:"regular",titled(h))
  })
  show heading.where(depth:3):h=>context{
    let n=counter(heading).at(h.location())
    text(size:10pt,weight:"regular",style:"italic",[#if h.numbering!=none {numbering(h.numbering,..n)} #h.body: ])
  }
  show heading.where(depth:4):it=>context{
    let n=counter(heading).at(it.location())
    text(size:10pt,weight:"regular",style:"italic",[#if it.numbering!=none {numbering(it.numbering,..n);h(.3em)}#it.body: ])
  }
  set math.equation(numbering:"(1)",number-align:end)
  set figure.caption(separator:h(.45em))
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[TABLE],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,justify:false)
  show figure.caption.where(position:top):it=>context align(center,block(sticky:true,{
    set par(first-line-indent:0pt,leading:2pt)
    [#it.supplement #it.counter.display(it.numbering)]
    linebreak()
    caps(it.body)
  }))
  show table:set text(size:8pt)
  show table:set par(first-line-indent:0pt,leading:2pt)
  set table(inset:(x:2pt,y:2pt))
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set super(typographic:false,baseline:-2pt,size:.65em)
  show footnote.entry:set par(first-line-indent:0pt)
  show link:l=>{
    show regex("\\S{30,}"):x=>x.text.clusters().chunks(8).map(s=>s.join()).join(sym.zws)
    l
  }
  let units-of(a)=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}).filter(x=>x!="").dedup().join("; ")
  let groups=authors.map(units-of).dedup()
  let author-block(u)=align(center,block({
    set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:2pt)
    let people=authors.filter(a=>units-of(a)==u)
    text(size:11pt,people.map(a=>a.name).join(", "))
    if u!=""{linebreak();u}
    let mails=people.filter(a=>a.at("email",default:"")!="").map(a=>link("mailto:"+a.email,a.email))
    if mails.len()>0{linebreak();mails.join(", ")}
  }))
  let front={
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    align(center,block(below:10pt,text(size:24pt,weight:"regular",meta.title)))
    if groups.len()>0{
      let limit=calc.min(3,groups.len())
      for group in groups.chunks(limit){
        let layout-cols=group.map(_=>1fr)
        grid(columns:layout-cols,column-gutter:8pt,row-gutter:5pt,..group.map(author-block))
        v(3pt)
      }
    }
  }
  context{
    let measured=measure(front,width:width).height
    if measured>height - 36pt{
      set page(..setup,columns:1)
      front
    }else{
      place(top+left,scope:"parent",float:true,clearance:12pt,block(width:100%,front))
    }
  }
  let doi=if blind{""}else{meta.at("doi",default:"").replace(regex("^https?://(dx\\.)?doi\\.org/"),"")}
  let meeting-year=meta.at("meeting_year",default:"2027")
  let valid-year=meeting-year.match(regex("^[0-9]{4}$"))!=none
  let has-doi=not blind and valid-year and doi.match(regex("^10\\.14722/ndss\\."+meeting-year+"\\.2[34][0-9]{4}$"))!=none
  if has-doi{
    place(bottom+left,scope:"column",float:true,clearance:3pt,block(width:252pt,{
      set text(size:8pt)
      set par(first-line-indent:0pt,justify:false,leading:1pt,spacing:0pt)
      line(length:100%,stroke:.5pt)
      v(2pt)
      [Network and Distributed System Security (NDSS) Symposium #meeting-year]
      linebreak()
      [#meta.at("meeting_date_place",default:"22–26 March 2027, Seoul, Republic of Korea")]
      linebreak()
      [ISBN #meta.at("meeting_isbn",default:"978-1-970672-09-1")]
      linebreak()
      let u="https://dx.doi.org/"+doi
      link(u,u)
      linebreak()
      link("https://www.ndss-symposium.org","www.ndss-symposium.org")
    }))
  }
  let abstracts=("abstract","abstract-en").map(k=>slots.at(k,default:none)).filter(x=>x!=none and x!=[])
  if abstracts.len()>0{
    block({set text(size:9pt,weight:"bold");set par(first-line-indent:0pt,leading:2pt)
      [#emph[Abstract]—#abstracts.join(parbreak())]})
  }
  oni-run-in-headings(slots.body,levels:(3,4))
  if not blind and "acknowledgements" in slots{heading(numbering:none)[Acknowledgment];slots.acknowledgements}
  if "ethics-considerations" in slots{heading(numbering:none)[Ethics Considerations];slots.at("ethics-considerations")}
  if slots.bibliography!=none{heading(numbering:none)[References];render-bib(slots.bibliography,size:8pt,leading:2pt,entry-spacing:0pt)}
  let app-num(..n)={
    let ns=n.pos()
    if ns.len()==1 {[Appendix #numbering("A",ns.first())]}else{numbering("A.1",..ns)}
  }
  counter(heading).update(0)
  set heading(numbering:app-num,supplement:[Appendix])
  if "appendix" in slots {
    let a=slots.appendix
    if not a.fields().at("children",default:(a,)).any(x=>x.func()==heading and x.depth==1) {heading[Supplementary Material]}
    oni-run-in-headings(a,levels:(3,4))
  }
  if has-doi and "artifact-appendix" in slots{heading[Artifact Appendix];slots.at("artifact-appendix")}
  if not has-doi and slots.at("artifact-appendix",default:none) not in (none,"",[],[ ]) {block(width:100%,oni-export-notice("Artifact appendix is included in the evaluated camera-ready paper. The content remains in your manuscript; use the assigned NDSS paper DOI for the named camera-ready copy.","制品附录用于通过制品评估的最终稿，内容仍保留在原稿；具名定稿请填写会务分配的 NDSS 论文 DOI。","製品附錄用於通過製品評估的定稿，內容仍保留在原稿；具名定稿請填寫會務分配的 NDSS 論文 DOI。"))}
}
