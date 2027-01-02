#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=meta.at("document_part",default:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let en-units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name_en",default:"")).filter(has).dedup()
  let en-orgs=authors.map(en-units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:20mm,right:20mm,top:25mm,bottom:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:2pt,spacing:2pt,justify:true)
  set footnote(numbering:page-footnotes("①"))
  set footnote.entry(separator:line(length:45mm,stroke:.5pt),clearance:7pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show footnote.entry:it=>{show super:x=>x.body;it}
  let front(c,face:zh-serif,size:10.5pt,weight:"regular",pos:left,above:4pt,below:4pt)=if has(c){
    block(width:100%,above:above,below:below,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:pos==left)
      align(pos,c)
    })
  }
  let labeled(l,v)=if has(v){front([#strong(l)#v])}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[文献核对]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:4pt,entry-spacing:4pt)}else{s("bib_manual")}
  }
  if mode=="references"{refs();return}
  let title-notes=if named{
    (if has(g("received_date")){[[收稿日期] #g("received_date")]},if has(g("revised_date")){[[修回日期] #g("revised_date")]},
    if has(g("funding")){[[基金项目] #g("funding")]},if has(g("author_bio")){[[作者简介] #g("author_bio")]},if has(g("contact")){[[通信信息] #g("contact")]}).filter(has)
  }else{()}
  front([#meta.title#if title-notes.len()>0{footnote(numbering:n=>[],title-notes.join(linebreak()))}],size:22pt,face:zh-strong,weight:"bold",pos:center,below:10pt)
  if authors.len()>0{
    let names=authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}])
    front(names.join("，"),size:12pt,pos:center)
    if orgs.len()>0{front([（#orgs.enumerate().map(((j,u))=>[#str(j+1). #u]).join("；")）],pos:center)}
  }
  labeled([[摘要] ],s("abstract"))
  if meta.keywords_list.len()>0{labeled([[关键词] ],meta.keywords_list.join("；"))}
  set heading(numbering:(..v)=>{
    let ns=v.pos()
    if ns.len()<=3{numbering(("一、","（一）","1.").at(ns.len()-1),ns.last())}else{numbering("（1）",ns.last())}
  })
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:1):set align(center)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:6pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
  if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[附录])
    let num(n)=numbering("A1",calc.max(1,counter(heading).get().first(default:1)),n)
    set figure(numbering:num)
    set math.equation(numbering:n=>[(#num(n))])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,[附录 #numbering("A",counter(heading).at(h.location()).first()) #h.body])
    }
    let ap=s("appendix")
    if not ap.at("children",default:(ap,)).any(x=>x.func()==heading and x.depth==1){heading[附加材料]}
    ap
  }
  if named and has(s("acknowledgements")){labeled([致谢：],s("acknowledgements"))}
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    front(g("title_en"),face:latin-serif,size:14pt,weight:"bold",pos:center,above:10pt)
    let en-names=authors.filter(a=>has(a.at("name_en",default:""))).map(a=>[#a.name_en#if en-units(a).len()>0{super(en-units(a).map(u=>str(en-orgs.position(x=>x==u)+1)).join(","))}])
    if en-names.len()>0{front(en-names.join(", "),face:latin-serif,size:12pt,pos:center)}
    if en-orgs.len()>0{front([(#en-orgs.enumerate().map(((j,u))=>[#str(j+1). #u]).join("; "))],face:latin-serif,pos:center)}
    if has(s("abstract-en")){front([#strong[Abstract:] #s("abstract-en")],face:latin-serif)}
    if meta.keywords_en_list.len()>0{front([#strong[Key words:] #meta.keywords_en_list.join("; ")],face:latin-serif)}
  }
  if mode=="complete"{refs()}
  else if has(s("bib_manual")){front([本刊以页下注标明出处，文末不列文献表；手录文献保留在文献核对稿及完整核对稿。])}
}
