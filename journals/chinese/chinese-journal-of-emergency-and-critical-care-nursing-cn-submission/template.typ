#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures.with(translated:(image:[Figure],table:[Table]),layout:p=>{
    let caps=block(width:100%,sticky:p.above,above:if p.above{0pt}else{4pt},below:if p.above{4pt}else{0pt},{
      set text(font:zh-serif,size:10.5pt,weight:"bold")
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      align(center,p.captions)
    })
    if p.above{caps;p.body}else{p.body;caps}
    if p.note!=none{block(above:3pt,p.note)}
    p.footnotes
  })
  let has(x)=x not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let people=if meta.is_blind{()}else{meta.authors}
  let units=people.map(a=>a.affiliation_list).flatten().dedup(key:u=>u.name)
  let byline(en:false)=people.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ix=a.affiliation_list.map(u=>units.position(x=>x.name==u.name)+1).dedup()
    if has(n){[#n#if units.len()>1 and ix.len()>0{super(ix.map(str).join(","))}#if a.at("corresponding",default:false){super(sym.ast)}]}
  }).filter(has).join(if en{", "}else{"，"})
  let unitline(en:false)=units.enumerate().map(((i,u))=>{
    let n=u.at(if en{"name_en"}else{"name"},default:"")
    if has(n){[#if units.len()>1{[(#(i+1)) ]}#n]}
  }).filter(has).join(if en{"; "}else{"；"})
  let cor=people.filter(a=>a.at("corresponding",default:false))
  if cor.len()==0{
    let candidate=people.find(a=>has(a.at("email",default:"")))
    if candidate!=none{cor=(candidate,)}
  }
  let email=cor.map(a=>a.at("email",default:"")).filter(has)
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.5pt,spacing:6pt,justify:true)
  let row(c,font:zh-serif,size:12pt,bold:false,centered:false,space:5pt,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:5pt,justify:not centered)
      align(if centered{center}else{left},c)
    })
  }
  let titles(en:false,author:true)={
    if en{
      row(m("title_en"),font:latin-serif,size:15pt,bold:true,centered:true,sticky:true)
      if author{row(byline(en:true),font:latin-serif,centered:true);row(unitline(en:true),font:latin-serif,size:11pt,centered:true)}
    }else{
      row(meta.title,font:zh-strong,size:18pt,bold:true,centered:true,sticky:true)
      if author{row(byline(),centered:true);row(unitline(),size:11pt,centered:true)}
    }
  }
  let abs(en:false)={
    let labels=if en{("Objective","Methods","Results","Conclusions")}else{("目的","方法","结果","结论")}
    let keys=("objective","methods","results","conclusions")
    let parts=keys.zip(labels).map(((k,l))=>{
      let c=s("abstract-"+if en{"en-"+k}else{k})
      if has(c){[#strong(l)#h(.5em)#c]}
    }).filter(has)
    let raw=s(if en{"abstract-en"}else{"abstract"})
    if has(raw){row([#strong(if en{[Abstract: ]}else{[摘要：]})#raw],font:if en{latin-serif}else{zh-serif})}
    if parts.len()>0{
      if not has(raw){row([#strong(if en{[Abstract]}else{[摘要]})],font:if en{latin-serif}else{zh-serif},sticky:true)}
      for c in parts{row(c,font:if en{latin-serif}else{zh-serif},space:2pt)}
    }
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if kw.len()>0{row([#strong(if en{[Keywords: ]}else{[关键词：]})#kw.join(if en{"; "}else{"；"})],font:if en{latin-serif}else{zh-serif})}
  }
  let line(tag,k)=if has(m(k)){row([#strong(tag)#m(k)])}
  let named-sheet()={
    titles();titles(en:true)
    if email.len()>0{row([通信作者邮箱：#email.join("；")])}
    line([联系电话：],"telephone")
    line([通讯地址及邮编：],"address")
    line([职称：],"degree_position")
    line([基金项目：],"funding")
  }
  let named-main-info()={
    if email.len()>0{row([通信作者邮箱：#email.join("；")])}
    line([基金项目：],"funding")
    line([联系电话：],"telephone")
    line([通讯地址及邮编：],"address")
    line([职称：],"degree_position")
  }
  let statement(tag,k)={
    let v=s(if meta.is_blind{k+"-blind"}else{k})
    if has(v){row([#strong(tag)#v])}
  }
  set heading(numbering:"1.1.1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:11pt)
  show heading.where(level:4):set text(size:10.5pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:10pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},align:center+horizon,inset:(x:3pt,y:3pt))
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",supplement:[式])
  let appendices(doc)={
    counter(heading).update(0)
    set heading(supplement:[附录],numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1{[附录 #numbering("A",ns.first())]}else{numbering("A.1",..ns)}
    })
    let nodes=doc.fields().at("children",default:(doc,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).fields().at("depth",default:1)==1)
    let part(c,letter)={
      for kind in (image,table){counter(figure.where(kind:kind)).update(0)}
      counter(math.equation).update(0)
      let n(i)=letter+str(i)
      show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n)
      set math.equation(numbering:i=>"("+n(i)+")")
      c
    }
    if cuts.len()==0{heading(numbering:none)[附录 A];counter(heading).update(1);part(doc,"A")}
    else{for (i,start) in cuts.enumerate(){
      let stop=cuts.at(i+1,default:nodes.len())
      nodes.at(start)
      let pre=if i==0{nodes.slice(0,start)}else{()}
      part((pre+nodes.slice(start+1,stop)).join(),numbering("A",i+1))
    }}
  }
  let refs()=if has(s("bib_manual")) or has(s("bibliography")) or slots.bib_entries.len()>0{
    heading(numbering:none)[参考文献]
    let tr=(:)
    for ln in m("translated_refs").split("\n"){
      let v=ln.split("=")
      if v.len()>1 and v.first()!=""{tr.insert(v.first(),v.slice(1).join("="))}
    }
    if slots.bib_entries.len()>0 and tr.len()>0{
      render-bib(s("bib_manual"),size:10.5pt,leading:5.25pt,hanging-indent:2em)
      let entries=slots.bib_entries.map(e=>{
        let v=tr.at(e.key,default:none)
        if has(v){e.insert("body",[#e.body#linebreak()#text(font:latin-serif,v)])}
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:10.5pt,leading:5.25pt,hanging-indent:2em)
    }else{render-bib(s("bibliography"),size:10.5pt,leading:5.25pt,hanging-indent:2em)}
  }
  let part=m("document_part",d:"main")
  if part=="title-page"{named-sheet()}
  else{
    if part=="complete" and not meta.is_blind{named-sheet();pagebreak(weak:true)}
    titles();abs()
    titles(en:true);abs(en:true)
    if not meta.is_blind and part!="complete"{named-main-info()}
    if meta.is_blind{line([基金项目：],"funding_blind")}
    if has(s("body")){s("body")}
    statement([伦理审批：],"ethics-statement")
    statement([注册信息：],"trial-registration")
    if has(s("appendix")){appendices(s("appendix"))}
    if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
    let contributions=s(if meta.is_blind{"author-contributions-blind"}else{"author-contributions"})
    if (m("article_type",d:"research")=="research" and has(s("body"))) or has(contributions){row([#strong[作者贡献声明：]#if has(contributions){contributions}])}
    let conflict=s(if meta.is_blind{"competing-interests-blind"}else{"competing-interests"})
    if has(s("body")) or has(conflict){row([#strong[利益冲突声明：]#if has(conflict){conflict}])}
    refs()
  }
}
