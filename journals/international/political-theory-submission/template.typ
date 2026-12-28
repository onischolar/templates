#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"review-copy")
  let named=not meta.is_blind and mode in ("manuscript","title","review-copy")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set footnote.entry(gap:15.6pt)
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
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block(width:100%,sticky:true,[#strong(a.name)#if units.len()>0{linebreak();units.join("; ")}#if has(a.at("orcid",default:"")){linebreak();[ORCID: #a.orcid]}])
      if a.at("corresponding",default:false){
        block([*Correspondence:* #a.name#for v in (a.at("address",default:""),a.at("phone",default:""),a.at("email",default:"")){if has(v){linebreak();v}}])
      }
    }
    section("Contact details","contact-details")
    section("Present address","present-address")
  }
  let keywords()=if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  let abstract()={
    section("Abstract","abstract")
    if present("trial-registration"){block([*Trial registration:* #s("trial-registration")])}
    keywords()
  }
  let appendix()={
    let material=s("appendix")
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      if mode!="supplement" or i>0{pagebreak(weak:true)}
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
  let main-text()={s("body");s("figures");s("tables");appendix()}
  if mode=="title"{
    title();identity()
    if named{section("Author biography","author-biography")}
    abstract()
  }else if mode=="references"{
    title(t:[Reference checking copy]);refs()
  }else if mode=="supplement"{
    title(t:[Supplementary material]);s("supplement")
  }else{
    title()
    if named{identity()}
    main-text()
    if present("abstract") or meta.keywords_list.len()>0{
      if mode=="review-copy"{abstract()}
      else{notice("The abstract and keywords belong in the separate title-page file. Choose Separate title page to export them.","摘要和关键词请随独立题名页另交。","摘要和關鍵詞請隨獨立題名頁另交。")}
    }
    if mode=="review-copy"{
      if named{section("Author biography","author-biography")}
      section("Supplementary material","supplement")
      refs()
    }else{
      if named and present("author-biography"){notice("The author biography belongs in the separate title-page file.","作者简介请随独立题名页另交。","作者簡介請隨獨立題名頁另交。")}
      if present("bib_manual"){notice("Political Theory uses notes without a separate bibliography. Choose Reference checking copy to see the entered reference list; the submission itself uses Chicago notes.","本刊使用芝加哥脚注文献、不附文献表；手录文献请在文献核对稿查看。","本刊使用芝加哥註腳文獻、不附文獻表；手錄文獻請在文獻核對稿查看。")}
      if present("supplement"){notice("Supplementary material is available in the separate Supplementary material export.","补充材料请单独导出。","補充資料請單獨匯出。")}
    }
  }
}
