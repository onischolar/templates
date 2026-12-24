#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let serif=(..latin-serif,..zh-serif)
  let sans=(..latin-sans,..zh-sans)
  let kai=(..latin-serif,..zh-kai)
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let split(s)=if s in ("",none){()}else{s.split(regex("\\s*[；;]\\s*")).filter(x=>x!="")}
  let aff(a,k)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="").map(u=>u.at(if k=="affiliation"{"name"}else{"name_en"},default:""))
  let places=authors.map(a=>aff(a,"affiliation")).flatten().dedup()
  let tex(c,s:9pt,font:serif,pitch:15.6pt,adj:left,style:"normal")=align(adj,block({
    set text(font:font,size:s,style:style)
    let g=calc.max(2pt,pitch - s)
    set par(first-line-indent:0pt,justify:false,leading:g,spacing:g)
    c
  }))
  let people(english:false)={
    let k=if english{"name_en"}else{"name"}
    let aa=authors.filter(a=>a.at(k,default:"")!="")
    if aa.len()>0 {
      let marks=places.len()>1
      tex(aa.map(a=>{
        let ii=aff(a,"affiliation").dedup().map(u=>str(places.position(p=>p==u)+1)).join(",")
        [#a.at(k)#if marks and ii!=""{super(ii)}]
      }).join(if english{", "}else{"，"}),s:14pt,pitch:20pt,adj:center)
      let orgs=places.enumerate().map(((i,u))=>{
        let label=if not english{u}else{
          aa.map(a=>{
            let n=aff(a,"affiliation").position(x=>x==u)
            if n==none{""}else{aff(a,"affiliation_en").at(n,default:"")}
          }).find(x=>x!="")
        }
        if label in ("",none){[]}else{[#if marks{str(i+1)+". " }#label]}
      }).filter(x=>x!=[])
      if orgs.len()>0{tex(orgs.join(if english{"; "}else{"；"}),s:7.5pt,pitch:20pt,adj:center,style:if english{"italic"}else{"normal"})}
    }
  }
  let front-abstract(english:false)={
    let tag=if english{[Abstract:]}else{[摘　要：]}
    let fields=if english{(("objective-en","Objective"),("method-en","Method"),("result-en","Result"),("conclusion-en","Conclusion"))}else{
      (("objective-cn","目的"),("method-cn","方法"),("result-cn","结果"),("conclusion-cn","结论"))
    }
    let parts=fields.map(((k,label))=>if slot(k)!=[]{[#strong(label)#h(.35em)#slot(k)]}else{[]}).filter(x=>x!=[])
    let base=slot(if english{"abstract-en"}else{"abstract"})
    let keys=if english{meta.keywords_en_list}else{meta.keywords_list}
    {
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:6.6pt,spacing:6.6pt)
      let formatted = base!=[] or parts.len()>0
      if formatted or keys.len()>0 {block([
        #if formatted { [#strong(tag)#h(.35em)#if base!=[]{base}#if parts.len()>0{[ #parts.join([ ])]}] }
        #if keys.len()>0 { if formatted{linebreak()};[#strong(if english{[Key words:]}else{[关键词：]})#h(.35em)#keys.join(if english{"; "}else{"；"})] }
      ])}
    }
  }
  let cname=[中国图象图形学报]
  let ename=[Journal of Image and Graphics]
  let formal=("volume","issue","issue_date","issue_date_en").any(k=>get(k)!="")
  let running=context if formal and counter(page).get().first()>1 {
    let vol=if get("volume")==""{[]}else{[第#get("volume")卷]}
    let issue=if get("issue")==""{[]}else{[第#get("issue")期]}
    let ven=if get("volume")==""{[]}else{[Vol. #get("volume")]}
    let ien=if get("issue")==""{[]}else{[No. #get("issue")]}
    set text(size:8pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    grid(columns:(1fr,2fr,1fr),align:(left,center,right),[#vol #issue],cname,[#ven #ien],
      get("issue_date"),ename,get("issue_date_en"))
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:595.3pt,height:816.5pt,margin:(x:56.7pt,y:72pt),header:running,header-ascent:20pt,numbering:none)
  set text(font:serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:true,leading:5.1pt,spacing:5.1pt)
  let caption-tag(k,v)=[#k#v]
  let dates=(if get("received")!=""{caption-tag("收稿日期:",get("received"))}else{[]},
    if get("revised")!=""{caption-tag("修回日期:",get("revised"))}else{[]}).filter(x=>x!=[])
  let fund=if blind{""}else{get("funding")}
  let fund-en=if blind{""}else{get("funding_en")}
  if dates.len()>0 or fund!="" or fund-en!="" {
    place(bottom+left,float:true,clearance:6pt,block(width:100%,{
      line(length:100pt,stroke:.45pt)
      if dates.len()>0{tex(dates.join("；"),pitch:13pt)}
      if fund!=""{tex([#strong[基金项目:] #fund],pitch:13pt)}
      if fund-en!=""{tex([#strong[Supported by:] #fund-en],pitch:13pt)}
    }))
  }
  let ccode=if get("document_code")==""{"A"}else{get("document_code")}
  let info=(if get("clc")!=""{[中图法分类号: #get("clc")]}else{[]},[文献标识码: #ccode],
    if get("article_id")!=""{[文章编号: #get("article_id")]}else{[]}).filter(x=>x!=[])
  tex(info.join(h(1em)))
  if not blind and get("citation_note")!=""{tex([论文引用格式：#get("citation_note")],pitch:22pt)}
  v(9pt);tex(strong(meta.title),s:22pt,font:sans,pitch:29pt,adj:center);v(4pt)
  people();v(7pt)
  front-abstract()
  if get("title_en")!="" or slot("abstract-en")!=[] or meta.keywords_en_list.len()>0 or ("objective-en","method-en","result-en","conclusion-en").any(k=>slot(k)!=[]) {
    if get("title_en")!=""{v(10pt);tex(strong(get("title_en")),s:14pt,pitch:20pt,adj:center)}
    people(english:true);v(6pt);front-abstract(english:true)
  }
  set page(paper:"a4",margin:(x:54pt,y:72pt),columns:2,header:running,header-ascent:20pt,numbering:none)
  set columns(gutter:21.2pt)
  set par(first-line-indent:(amount:15.75pt,all:true),justify:true,leading:5.1pt,spacing:5.1pt)
  set heading(numbering:"1.1")
  let hbox(it,n) = {
    set par(first-line-indent:0pt,justify:false,leading:3pt)
    set text(size:if it.depth==1 and n!=none{14pt}else{10.5pt},weight:if it.depth < 3{"bold"}else{"regular"},font:serif)
    block(sticky:true,above:5.1pt,below:3pt,{
      if n!=none{n;h(0.65em)}
      it.body
    })
  }
  show heading:h=>context hbox(h,if h.numbering==none{none}else{numbering(h.numbering,..counter(heading).at(h.location()))})
  set math.equation(numbering:"(1)",number-align:end,supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.55em))
  show figure.caption:set text(size:9pt)
  show figure.caption.where(kind:table):set text(weight:"bold")
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:false)
  let translation(f,label,v,weight:false)=context if f.caption!=none and f.numbering!=none {
    let body=[#label #f.caption.counter.display(f.numbering)#h(.55em)#v]
    tex(if weight{strong(body)}else{body},pitch:13.5pt,adj:center)
  }
  show figure.where(kind:image):f=>{
    show grid:g=>{show block.where(above:.35em):b=>block(above:4pt,text(size:7.5pt,b.body));g}
    show block.where(above:.35em):b=>if b.body.func()==align{text(size:7.5pt,b.body)}else{translation(f,"Fig.",b.body)}
    f
  }
  show figure.where(kind:table):f=>{
    let body=f.body.at("children",default:())
    if f.caption!=none and body.len()==2 and body.first().func()==table{
      let rendered=block(breakable:true,{
        f.caption
        {show block.where(above:.35em):b=>if b.body.func()!=align{translation(f,"Table",b.body,weight:true)};body.last()}
        body.first()
        {show block.where(above:.35em):b=>if b.body.func()==align{text(size:9pt,b.body)};body.last()}
      })
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:6pt,rendered)}else{rendered}
    }else{f}
  }
  set table(stroke:none,inset:(x:3pt,y:3pt))
  show table:set text(size:7.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table:t=>{
    let head=t.children.first(default:none)
    if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.8pt),..head.children,table.hline(stroke:.45pt)),
        ..t.children.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  show link:l=>{show regex("\\S{30,}"): x=>x.text.clusters().chunks(8).map(c=>c.join()).join(sym.zws);l}
  {
    show heading.where(depth:1): q=>if q.body in ([引言],[引　言],[绪论],[Introduction]){
      context {counter(heading).update(0);hbox(q,[0])}
    }else{q}
    slots.body
  }
  if not blind and slot("acknowledgements")!=[]{text(font:kai,size:9pt,[#strong[致　谢]#h(.65em)#slots.acknowledgements])}
  if slot("bibliography")!=[]{
    heading(numbering:none,[参考文献 (References)])
    show block:b=>[#b.body]
    render-bib(slots.bibliography,size:9pt,leading:5.5pt,entry-spacing:5.5pt,hanging-indent:15.75pt)
  }
  if slot("appendix")!=[]{set heading(numbering:"A.1");counter(heading).update(0);slots.appendix}
  if not blind {
    for (k,l) in (("biography","作者简介"),("corresponding-biography","通信作者"),("coauthor-biography","其他作者")){
      if slot(k)!=[]{heading(numbering:none,[#l]);slot(k)}
    }
    if slot("author-contact")!=[]{slot("author-contact")}
  }
}
