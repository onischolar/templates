#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],(),"")
  let mode=g("document_part",d:"main")
  let lrp-spacing=g("submission_spacing",d:"standard")=="double-single-references"
  let body-leading=if lrp-spacing{15.6pt}else{8.7pt}
  let ref-leading=if lrp-spacing{1.8pt}else{8.7pt}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let affiliations(a)=a.at("affiliation_list",default:()).map(x=>if has(x.at("name_en",default:"")){x.name_en}else{x.at("name",default:"")}).filter(has).dedup()
  let aff=authors.map(affiliations).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:body-leading,spacing:body-leading,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:16pt,below:body-leading,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:body-leading)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:if lrp-spacing{12pt}else{11pt})
  show figure.caption:set par(first-line-indent:0pt,leading:if lrp-spacing{body-leading}else{4.5pt},spacing:if lrp-spacing{body-leading}else{4.5pt},justify:false)
  show figure.caption.where(position:top):set block(sticky:true,below:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(inset:(x:4pt,y:3pt),align:left+top)
  show table:set text(size:if lrp-spacing{12pt}else{11pt})
  show table.cell:set par(first-line-indent:0pt,leading:if lrp-spacing{body-leading}else{4.5pt},spacing:if lrp-spacing{body-leading}else{4.5pt})
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3.8pt,spacing:3.8pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",number-align:right)
  let title()=if has(meta.title){block(width:100%,above:0pt,below:12pt,sticky:true,text(size:16pt,weight:"bold",meta.title))}
  let section(label,key)=if has(s(key)){heading(numbering:none,label);s(key)}
  let ident()={
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    if authors.len()>0{block(authors.map(a=>[#a.name#if affiliations(a).len()>0{super(affiliations(a).map(x=>numbering("a",aff.position(y=>y==x)+1)).join(","))}#if a.at("corresponding",default:false){super[\*]}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join([, ]))}
    for (i,u) in aff.enumerate(){block([#super(numbering("a",i+1)) #u])}
    for a in authors{
      if has(a.at("email",default:"")){block([#a.name: #a.email])}
      if has(a.at("address",default:"")){block(a.address)}
    }
    if has(g("correspondence_address")){block([Correspondence address: #g("correspondence_address")])}
    section("Contact details","contact-details")
    section("Author note","author-note")
  }
  let interests()={
    if has(s("conflicts")) or g("conflict_status")=="none"{
      heading(numbering:none)[Declaration of competing interests]
      if has(s("conflicts")){s("conflicts")}else{[None.]}
    }
  }
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",t))
  let language=meta.at("lang",default:"en-US")
  let loc(en,zh,tw)=if language in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}
  let private()={
    if mode in ("title","complete"){section("Acknowledgements","acknowledgements")}else if has(s("acknowledgements")){notice(loc("Acknowledgments belong on the separate title page.","致谢属于独立题名页。","致謝屬於獨立題名頁。"))}
    section("Funding","funding")
    section("Author contributions (CRediT)","author-contributions")
    if mode in ("title","complete"){interests()}else if has(s("conflicts")) or g("conflict_status")=="none"{notice(loc("The declaration of competing interests belongs on the separate title page.","利益冲突声明属于独立题名页。","利益衝突聲明屬於獨立題名頁。"))}
  }
  let ai()={
    let key=if named{"ai-declaration"}else{"ai-declaration-blind"}
    if has(s(key)){section("Declaration of generative AI and AI-assisted technologies in the manuscript preparation process",key)}
  }
  let abstract()={
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    if has(g("jel_codes")){block([*JEL classification:* #g("jel_codes")])}
  }
  let references()=if has(s("bibliography")) or has(s("bib_manual")){heading(numbering:none)[References];if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:ref-leading,entry-spacing:ref-leading,hanging-indent:1.27cm)}else{set par(leading:ref-leading,spacing:ref-leading);s("bib_manual")}}
  let appendix()={
    let body=s("appendix")
    if not has(body){return}
    let pieces=body.at("children",default:(body,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let begin=if i==0{0}else{cuts.at(i)}
      let finish=if cuts.len()==0{pieces.len()}else{cuts.at(i+1,default:pieces.len())}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      counter(heading).update((i,0))
      {
        set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{letter}else{letter+"."+ns.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(begin,finish).join()
      }
    }
  }
  let capture(body)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        pdf.artifact([#metadata((n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<artwork-export>])
      }
    }
    show table:t=>none
    show figure.where(kind:table):none
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<hidden-source-note>])}
    pdf.artifact(body)
  }
  let artwork(legends:false)=context{
    for (i,x) in query(<artwork-export>).map(m=>m.value).enumerate(){
      if not legends and i>0{pagebreak(weak:true)}
      if not legends{align(center,x.body)}
      if x.n!=none or x.title!=none{block(width:100%,above:6pt,sticky:true,[#x.supplement #x.n. #if x.title!=none{x.title}])}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let figures-only(body)={
    show figure.where(kind:image):set figure(alt:"Figure supplied separately")
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      block(width:100%,breakable:true,{
        if p!=none{block(width:100%,sticky:true,p.captions);if p.note!=none{p.note};p.footnotes}
        else if f.caption!=none{block(width:100%,sticky:true,f.caption)}
        text(style:"italic",[Figure supplied as a separate artwork file.])
      })
    }
    body
  }
  if mode=="title"{title();if named{ident();private()}else{if has(s("conflicts-blind")){section("Declaration of competing interests","conflicts-blind")}}}
  else if mode=="highlights"{heading(numbering:none)[Highlights];s("highlights")}
  else if mode=="graphical-abstract"{set page(width:13cm,height:5cm,margin:0pt,numbering:none);show image:set image(width:100%,height:100%,fit:"contain");show figure:it=>it.body;s("graphical-abstract")}
  else if mode=="biography"{title();if named{section("Author biographies","biography")}}
  else if mode in ("figures","captions"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<hidden-source-note>).any(m=>m.value==e.note.location()){e}}
    if mode=="captions"{section("Additional figure captions","figure-legends")}
    capture({s("body");s("figures");s("tables");appendix()})
    artwork(legends:mode=="captions")
  }
  else if mode=="supplement"{heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplementary file captions","supplementary-caption");if has(s("supplement")) or has(s("supplementary-caption")){references()}}
  else {
    title()
    if named{ident()}
    abstract()
    let manuscript()={s("body");s("figures");s("tables");appendix()}
    if mode=="main" and g("figures_placement",d:"embedded")=="separate"{figures-only(manuscript())}else{manuscript()}
    section("Additional figure captions","figure-legends")
    if named{private()}else{section("Declaration of competing interests","conflicts-blind")}
    section("Ethical approval",if named{"ethics"}else{"ethics-blind"})
    section("Data availability",if named{"data-availability"}else{"data-availability-blind"})
    ai()
    references()
    if mode=="complete"{
      section("Highlights","highlights")
      section("Graphical abstract","graphical-abstract")
      section("Supplementary material","supplement")
      section("Supplementary file captions","supplementary-caption")
      if named{section("Author biographies","biography")}
    }else if mode=="main"{
      let lang=meta.at("lang",default:"en-US")
      let loc(en,zh,tw)=if lang in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}
      if has(s("highlights")){notice(loc("Highlights are submitted separately.","研究亮点另行提交。","研究亮點另行提交。"))}
      if has(s("graphical-abstract")){notice(loc("The graphical abstract is submitted separately.","图形摘要另行提交。","圖形摘要另行提交。"))}
      if has(s("supplement")) or has(s("supplementary-caption")){notice(loc("Supplementary material and file captions are submitted separately.","补充材料和说明另行提交。","補充資料和說明另行提交。"))}
      if named and has(s("biography")){notice(loc("Author biographies are submitted separately.","作者简介另行提交。","作者簡介另行提交。"))}
    }
  }
}
