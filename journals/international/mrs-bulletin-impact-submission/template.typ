#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none, "", [], [ ], ())
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let kind=g("article_type",d:"article")
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:1.8pt,spacing:6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:5pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  set table(inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt)
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  let sec(t,k)=if has(s(k)){heading(numbering:none,t);s(k)}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",
    if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let units=people.map(aff).flatten().dedup()
  let author(a)={
    let ids=aff(a).map(p=>str(units.position(x=>x==p)+1)).join(",")
    [#a.name#super(ids+if a.at("corresponding",default:false){"*"}else{""})]
  }
  let front()={
    if has(meta.title){block(width:100%,below:10pt,text(size:18pt,weight:"bold",meta.title))}
    if named and people.len()>0{
      block(width:100%,below:6pt,people.map(author).join(", "))
      for (i,u) in units.enumerate(){block(text(size:11pt)[#super(str(i+1)) #u])}
      for a in people{
        let fields=((a.at("email",default:""),"Email"),(a.at("address",default:""),"Postal address"),(a.at("orcid",default:""),"ORCID"),(a.at("present_address",default:""),"Present address"),(a.at("note",default:""),"Author note"))
        for (v,k) in fields{
          if has(v) and not (k=="Postal address" and v in aff(a)){block(text(size:11pt)[#a.name — #k: #v])}
        }
      }
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:4pt)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:"A.1")
    s("appendix")
  }
  let cover()=if named{
    sec("Cover letter","cover-letter")
    sec("Suggested reviewers","reviewer-suggestions")
  }
  let supplement()=if has(s("supplement")){
    set heading(numbering:"S1.1")
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    let pieces=s("supplement").at("children",default:(s("supplement"),))
    outline(title:[Contents],depth:2)
    if not pieces.any(n=>n.func()==heading){heading(numbering:none)[Supplementary notes]}
    s("supplement")
  }
  if mode=="cover-letter"{
    front()
    cover()
  }else if mode=="supplement"{
    heading(outlined:false,numbering:none)[Supplementary information]
    front()
    if kind=="review"{notice("Supplementary information is not accepted with Impact reviews. This is a review copy.","Impact 综述不收补充信息；本文件供核对。","Impact 綜述不收補充資訊；本文件供核對。")}
    supplement()
    refs()
  }else{
    let type-name=if kind=="letter"{"Impact Letter"}else if kind=="review"{"Impact Review"}else if kind=="perspective"{"Impact Opinion & Perspective"}else{"Impact Article"}
    block(text(size:11pt,weight:"bold",type-name))
    front()
    sec("Abstract","abstract")
    sec("Impact statement","impact-statement")
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if has(s("body")){s("body")}
    appendix()
    if named{
      for (k,l) in (("acknowledgements","Acknowledgments"),("funding","Funding"),("author-contributions","Author contributions"),("data-availability","Data availability"),("code-availability","Code availability"),("competing-interests","Conflicts of interest"),("ai-declaration","AI declaration")){sec(l,k)}
    }else{
      sec("Data availability","data-availability-blind")
      sec("Code availability","code-availability-blind")
      sec("Conflicts of interest","competing-interests-blind")
    }
    refs()
    if has(s("supplement")){
      if mode=="complete"{heading(numbering:none)[Supplementary information];s("supplement")}
      else if kind=="review"{notice("Supplementary information is not accepted with Impact reviews.","Impact 综述不收补充信息。","Impact 綜述不收補充資訊。")}
      else{notice("Supplementary information is supplied separately.","补充信息另行提交。","補充資訊另行提交。")}
    }
    if named and (has(s("cover-letter")) or has(s("reviewer-suggestions"))){
      if mode=="complete"{cover()}
      else{notice("The cover letter and suggested reviewers are supplied separately.","投稿信和审稿人建议另行提交。","投稿信和審稿人建議另行提交。")}
    }
  }
}
