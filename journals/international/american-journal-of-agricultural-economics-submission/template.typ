#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix()={
    let material=s("appendix")
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}

        pieces.slice(start,end).join()
      }
    }
  }

  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block(width:100%,[#strong(a.name)#if units.len()>0{linebreak();units.join("; ")}#for v in (a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")){if has(v){linebreak();v}}])
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
    }
  }
  let cover()={
    title(t:[Cover letter])
    title()
    if named{
      identity()
      section("Pre-publication policy","prepublication-statement")
      section("Financial and competing interests","conflicts")
      section("Funding","funding")
      section("Research involving human subjects","ethics")
      section("Data and code sharing","data-availability")
      section("Acknowledgments","acknowledgements")
      for (k,t) in (("word_count","Main text word count"),("table_count","Number of tables"),("figure_count","Number of figures")){
        if has(g(k)){block([#strong(t): #g(k)])}
      }
      section("Cover letter","cover-letter")
    }
  }
  let manuscript()={
    title()
    section("Abstract","abstract")
    if ("body","figures","tables","appendix","bibliography","bib_manual","supplement").any(present) or meta.keywords_list.len()>0 or has(g("jel_codes")) or people.len()>0{
      pagebreak(weak:true)
      if named{identity()}
      if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.sorted().join(", ")])}
      if has(g("jel_codes")){block([*JEL classification:* #g("jel_codes")])}
      s("body")
      s("figures")
      s("tables")
      if present("bibliography") or present("bib_manual"){pagebreak(weak:true);refs()}
      appendix()
      if present("supplement"){section("Supplementary material","supplement")}
      if named and mode=="manuscript" and ("prepublication-statement","conflicts","funding","ethics","data-availability","acknowledgements","cover-letter").any(present){
        notice("Author disclosures and acknowledgments are supplied in the separate cover letter.","作者披露及致谢另列于投稿信。","作者披露及致謝另列於投稿信。")
      }
    }
  }
  if mode=="cover"{cover()}
  else if mode=="complete" and named{cover();pagebreak(weak:true);manuscript()}
  else{manuscript()}
}
