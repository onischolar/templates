#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","title","disclosure","supplement","cover","review-copy")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:8.7pt,spacing:8.7pt,justify:false)
  set heading(numbering:(..n)=>if n.pos().len()==1{str(n.pos().first())+"."}else{n.pos().map(str).join(".")})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:17.4pt,below:8.7pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:8.7pt,sticky:true,align(center,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix(material,online:false)={
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      if mode!="supplement" or i>0{pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      let label-text=if online{[Online Appendix #letter]}else if cuts.len()>1{[Appendix #letter]}else{[Appendix]}
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{if cuts.len()<=1 and not online{[]}else{letter}}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:17.4pt,below:8.7pt,sticky:true,strong([#label-text#if h.body!=[Appendix]{[: #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let note()=if named{
    let keys=("author-note","funding","acknowledgements","conflicts")
    let titles=("Author note","Financial support","Acknowledgments","Disclosures")
    if keys.any(present){
      footnote(numbering:_=>text("*"),{for (i,k) in keys.enumerate(){if present(k){block([#strong(titles.at(i)): #s(k)])}}})
      counter(footnote).update(0)
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for (i,a) in people.enumerate(){
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block([#strong(a.name)#if units.len()>0{[: #units.join("; ")]}#for v in (a.at("email",default:""),a.at("orcid",default:""),a.at("address",default:""),a.at("present_address",default:"")){if has(v){[; #v]}}])
    }
    section("Contact details","contact-details")
  }
  let disclosures(select:false)=if named and present("author-disclosures"){
    set heading(numbering:none)
    let material=s("author-disclosures")
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    let author=g("disclosure_author")
    let matches=if select and has(author){cuts.filter(i=>number-text(pieces.at(i).body)==author)}else{()}
    if cuts.len()==0{material}
    else{
      let indices=if matches.len()>0{matches.map(v=>cuts.position(x=>x==v))}else{range(cuts.len())}
      for (j,i) in indices.enumerate(){
        if j>0{pagebreak(weak:true)}
        pieces.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:pieces.len())).join()
      }
    }
  }
  let front()={
    title(t:[#meta.title#note()])
    identity()
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
    if has(g("jel_codes")){block([*JEL codes:* #g("jel_codes")])}
    if has(g("word_count")){block([*Word count:* #g("word_count")])}
  }
  if mode=="title"{front()}
  else if mode=="cover"{title(t:[Cover letter]);title();identity();if named{s("cover-letter")}}
  else if mode=="disclosure"{title(t:[Disclosure statement]);title();disclosures(select:true)}
  else if mode=="supplement"{title(t:[Online appendices]);title();identity();appendix(s("supplement"),online:true);refs()}
  else{
    front()
    if present("body") or present("figures") or present("tables"){if present("abstract") or people.len()>0{pagebreak(weak:true)};counter(heading).update(0)}
    s("body");s("figures");s("tables")
    if named{
      section("Author contributions","author-contributions")
      section("Data and code availability","data-availability")
      section("Ethics approval","ethics")
      section("AI disclosure","ai-declaration")
    }else{
      section("Data and code availability","data-availability-blind")
      section("Ethics approval","ethics-blind")
      section("AI disclosure","ai-declaration-blind")
      section("Financial disclosures","conflicts-blind")
    }
    appendix(s("appendix"))
    refs()
    if present("supplement"){
      if mode=="review-copy"{appendix(s("supplement"),online:true)}
      else{notice("Online appendices are submitted separately.","在线附录另交。","線上附錄另交。")}
    }
    if named and present("author-disclosures"){
      if mode=="review-copy"{pagebreak(weak:true);heading(numbering:none)[Individual disclosures];disclosures()}
      else{notice("Individual author disclosures are submitted separately.","逐作者披露另交。","逐作者披露另交。")}
    }
    if named and present("cover-letter"){
      if mode=="review-copy"{section("Cover letter","cover-letter")}
      else{notice("The cover letter is submitted separately.","投稿信另交。","投稿信另交。")}
    }
  }
}
