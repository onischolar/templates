#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none, "", [], [ ], ())
  let mode=g("document_mode",d:"main")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let title=meta.title
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1em,all:false),leading:4pt,spacing:4pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt)
  show raw.where(block:true):oni-raw-block
  show footnote: f => [ (#f.body)]
  show footnote.entry: _=>[]
  set footnote.entry(separator:none)
  let section(label,key)=if has(s(key)){heading(numbering:none,label);s(key)}
  let notice(en,cn,tw)=block(width:100%,above:6pt,below:6pt,
    text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{cn}else{en}))
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let units=people.map(aff).flatten().dedup()
  let a-name(a)={
    let ids=aff(a).map(p=>str(units.position(x=>x==p)+1)).join(",")
    let mark=ids+if a.at("corresponding",default:false){"*"}else{""}
    [#a.name#if has(mark){super(mark)}]
  }
  let front()={
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    align(center,{
      if has(g("article_type")){block(text(size:11pt,g("article_type")))}
      if has(title){block(below:12pt,text(size:16pt,weight:"bold",title))}
      if named and people.len()>0 {
        block(below:8pt,people.map(a-name).join([, ],last:[ and ]))
        for (i,u) in units.enumerate(){block(text(size:11pt)[#super(str(i+1)) #u])}
      }
    })
    if named{
      for a in people{
        let fields=((a.at("email",default:""),"Email"),(a.at("phone",default:""),"Phone"),(a.at("address",default:""),"Postal address"),(a.at("present_address",default:""),"Present address"),(a.at("note",default:""),"Author note"),(a.at("orcid",default:""),"ORCID"))
        for (v,k) in fields{if has(v) and not (k=="Postal address" and v in aff(a)){block(text(size:11pt)[#a.name — #k: #v])}}
      }
      if has(g("corresponding_fax")){block(text(size:11pt)[Fax: #g("corresponding_fax")])}
    }
  }
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References]
      if has(s("bibliography")) {render-bib(s("bibliography"),size:11pt,leading:3pt,entry-spacing:3pt)}
      else{s("bib_manual")}
    }
  }
  let disclosure()={
    if named{
      for (key,label) in (("acknowledgements","Acknowledgments"),("funding","Funding"),("author-contributions","Author contributions"),("competing-interests","Competing interests"),("data-availability","Data availability"),("code-availability","Code availability"),("ai-declaration","AI declaration")) {section(label,key)}
    }else{
      section("Competing interests","competing-interests-blind")
      section("Data availability","data-availability-blind")
      section("Code availability","code-availability-blind")
    }
  }
  let abstract()=if has(s("abstract")){
    block(width:100%,above:10pt,below:8pt,{
      set par(first-line-indent:0pt)
      s("abstract")
    })
  }
  let appendix()=if has(s("appendix")){
    let a=s("appendix")
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:"A.1")
    a
  }
  if mode=="cover-letter"{
    heading(numbering:none)[Cover letter]
    front()
    if named{s("cover-letter")}
  }else if mode=="supplement"{
    heading(numbering:none)[Supplementary material]
    front()
    set heading(numbering:"S1.1")
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplementary-data")
    refs()
  }else{
    front()
    abstract()
    if has(g("pacs")){block(width:100%,below:4pt,[#strong[PACS:] #g("pacs")])}
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join(", ")])}
    if has(s("body")){
      {
        let body=s("body")
        let items=body.at("children",default:(body,))
        let pending=()
        let markers=()
        let flush(pending,markers)={
          for h in pending{
            block(width:100%,height:0pt,above:0pt,below:0pt,sticky:true,{show heading: _=>[];h})
          }
          for marker in markers{marker}
          text(weight:"regular",pending.map(h=>h.body+[. ]).join())
        }
        for n in items{
          if n.func()==heading{pending.push(n)}
          else if pending.len()>0 and n.func() in (parbreak,[ ].func()){}
          else if pending.len()>0 and n.func() in ((context none).func(),metadata){markers.push(n)}
          else{
            if pending.len()>0{flush(pending,markers);pending=();markers=()}
            n
          }
        }
        if pending.len()>0{flush(pending,markers)}
      }
    }
    disclosure()
    appendix()
    refs()
    if has(s("supplementary-data")){
      if mode=="review-copy"{section("Supplementary material","supplementary-data")}
      else{notice("Supplementary material is supplied separately.","补充材料另行提交。","補充材料另行提交。")}
    }
    if named and has(s("cover-letter")){
      if mode=="review-copy"{section("Cover letter","cover-letter")}
      else{notice("Cover letter is supplied separately.","投稿信另行提交。","投稿信另行提交。")}
    }
  }
}
