#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let rapid=g("article_type",d:"regular")=="rapid"
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set columns(gutter:5mm)
  set page(paper:"a4",margin:(x:18.4mm,y:22mm),numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:11.05pt,all:false),leading:3.8pt,spacing:4pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:15pt,below:8pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(size:11pt,weight:"bold")
  show heading.where(level:3):set text(size:10pt,weight:"bold")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top,separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[ ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3.8pt,spacing:4pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:6pt)
  show table:set footnote(numbering:"a")
  set footnote.entry(clearance:7pt,gap:3pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:7.25pt,spacing:8pt)
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:8pt,sticky:true,text(font:latin-serif,size:16pt,weight:"bold",t))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:10pt,leading:3.8pt,entry-spacing:4pt,hanging-indent:12pt)}
    else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)={
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
  
      units.dedup()
    }
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>str(units.position(v=>v==u)+1)).join(",")
      if people.len()>0{let names=people.map(a=>[#strong(a.name)#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}]).join([, ]);block(width:100%,align(left,[#names]))}
    for (i,u) in units.enumerate(){block([#super(str(i+1)) #u])}
    for a in people{
      if has(a.at("address",default:"")) or has(a.at("email",default:"")) or has(a.at("orcid",default:"")) or has(a.at("note",default:"")) or has(a.at("present_address",default:"")) or a.at("corresponding",default:false){
        block(width:100%,[#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#for v in (a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:""),a.at("note",default:"")){if has(v){linebreak();v}}#if has(a.at("present_address",default:"")){linebreak();[Present address: #a.present_address]}])
      }
    }
    section("Contact details","contact-details")
  }
  let keywords()=if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(" · ")])}
  let abstract()={
    if present("abstract"){block(width:100%)[*Abstract* #s("abstract")]}
    keywords()
  }
  let preliminary()={
    if named {
      if present("acknowledgements") or present("funding"){
        heading(numbering:none)[Acknowledgments]
        s("acknowledgements");s("funding")
      }
    }
  }
  let disclosure()={
    let keys=if named and present("ai-declaration"){("ai-declaration",)}else{("ai-declaration-blind",)}
    let vals=keys.map(s).filter(has)
    if vals.len()>0{heading(numbering:none)[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process];for v in vals{v;parbreak()}}
  }
  let appendix()={
    let material=s("appendix")
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      {
        for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
        set figure(numbering:n=>numbering("A1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>numbering("A",i+1)+if n.pos().len()>1{"."+n.pos().slice(1).map(str).join(".")}else{""})
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:8pt,sticky:true,strong([Appendix #numbering("A",i+1). #h.body]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let declarations()={
    heading(numbering:none)[Statements and declarations]
    section("Author contributions",if named{"author-contributions"}else{"author-contributions-blind"})
    heading(level:2,numbering:none)[Conflict of interest]
    let c=if named and present("conflicts"){s("conflicts")}else{s("conflicts-blind")}
    if has(c){c}
    else if g("conflict_status")=="none"{[The authors declare no conflicts of interest.]}
    section("Ethics approval",if named and present("ethics"){"ethics"}else{"ethics-blind"})
    heading(level:2,numbering:none)[Data availability statement]
    let da=if named and present("data-availability"){s("data-availability")}else{s("data-availability-blind")}
    if has(da){da}
    disclosure()
  }
  if mode=="title"{title();identity();preliminary();if named{section("Recommended reviewers","recommended-reviewers")};declarations();return}
  if mode=="appendix"{title(t:[Appendix]);appendix();refs();return}
  if mode=="supplement"{title(t:[Supplementary material]);section("Supplementary material","supplementary");refs();return}
  if mode=="highlights"{title();section("Highlights","highlights");return}
  if mode=="cover"{title();identity();if named{section("Cover letter","cover-letter");section("Recommended reviewers","recommended-reviewers")};return}
  if mode=="graphical"{title();s("graphical-abstract");return}
  let chinese()={
    if has(g("title_zh")){title(t:g("title_zh"))}
    if named and has(g("authors_zh")){block(g("authors_zh"))}
    section("摘要","abstract-zh")
    if has(g("keywords_zh")){block([关键词：#g("keywords_zh")])}
  }
  if mode=="chinese"{chinese();return}
  let front={
    set par(justify:false,first-line-indent:0pt)
    title();identity();abstract()
    if named and present("recommended-reviewers"){
      if mode=="complete"{section("Recommended reviewers","recommended-reviewers")}
      else{notice("Recommended reviewer details are supplied on the separate title page.","推荐审稿人信息列于独立题名页。","推薦審稿人資訊列於獨立題名頁。")}
    }
  }
  set page(columns:if g("columns",d:"two")=="one"{1}else{2})
  context {
    if g("columns",d:"two")=="one" or measure(front,width:173.2mm).height>150mm {
      set page(columns:1)
      front
    } else {place(top+left,scope:"parent",float:true,clearance:6pt,block(width:100%,front))}
  }
  section("Abbreviations","abbreviations")
  if present("body"){
    if rapid {
      show heading:h=>[#strong(h.body). ]
      s("body")
    }else{oni-run-in-headings(s("body"),levels:(4,5,6,7,8,9))}
  }
  s("figures")
  s("tables")
  if present("appendix"){
    if mode=="complete"{appendix()}
    else{notice("Appendix material is supplied separately.","附录另交。","附錄另交。")}
  }
  if named{preliminary()}
  declarations()
  refs()
  if mode=="complete"{
    section("Highlights","highlights")
    if named{section("Cover letter","cover-letter")}
    section("Graphical abstract","graphical-abstract")
    chinese()
  }else{
    if present("highlights"){notice("Highlights are supplied separately.","研究亮点另交。","研究亮點另交。")}
    if named and present("cover-letter"){notice("The cover letter is supplied separately.","投稿信另交。","投稿信另交。")}
    if present("graphical-abstract"){notice("The graphical abstract is supplied separately.","图文摘要另交。","圖文摘要另交。")}
    if has(g("title_zh")) or present("abstract-zh"){notice("Chinese article information is supplied separately.","中文文章信息另交。","中文文章資訊另交。")}
  }
  if has(s("supplementary")){
    if mode=="complete"{pagebreak(weak:true);section("Supplementary material","supplementary")}
    else{notice("Supplementary material is supplied separately.","补充材料另交。","補充材料另交。")}
  }
}
