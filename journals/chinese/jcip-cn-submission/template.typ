#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  let value(k)={let a=meta.at(k,default:none);if a==none{""}else{str(a)}}
  let has(k)=slots.at(k,default:none) not in (none,[])
  let en=latin-serif
  let song=en+zh-serif
  let hei=latin-serif.slice(0,-2)+zh-sans
  let kai=latin-serif.slice(0,-2)+zh-kai
  let width=475.8pt
  let issue=value("issue")
  let vol=value("volume")
  let year=value("year")
  let month=value("month")
  let mth=("Jan.","Feb.","Mar.","Apr.","May","June","July","Aug.","Sept.","Oct.","Nov.","Dec.")
  let month-en=if month.match(regex("^(0?[1-9]|1[012])$"))!=none{mth.at(int(month) - 1)}else{""}
  let linebox(c,font:song,s:10.5pt,w:"regular",leading:4pt,j:false)=block(width:100%,{
    set par(first-line-indent:0pt,justify:j,leading:leading,spacing:0pt)
    text(c,font:font,size:s,weight:w)
  })
  let mid(c,font:song,s:10.5pt,w:"regular",leading:4pt)=align(center,linebox(c,font:font,s:s,w:w,leading:leading))
  let header=context{
    let n=here().page()
    if n==1{
      let cn-left=[
        #if vol!=""{[第 #vol 卷]}#if issue!=""{[ 第 #issue 期]}
        #linebreak()
        #if year!=""{[#year 年]}#if month!=""{[ #month 月]}
      ]
      let en-right=[
        #if vol!=""{[Vol. #vol]}#if issue!=""{[, No. #issue]}
        #linebreak()
        #if month-en!=""{month-en}#if year!=""{[#if month-en!=""{[, ]}#year]}
      ]
      grid(columns:(1fr,2fr,1fr),align:(left,center,right),linebox(cn-left,s:9pt,leading:2pt),
        mid([中文信息学报#linebreak()JOURNAL OF CHINESE INFORMATION PROCESSING],s:9pt,leading:2pt),
        linebox(en-right,font:en,s:9pt,leading:2pt))
      v(2pt);line(length:100%,stroke:.55pt)
    }else{
      let first=people.at(0,default:(:)).at("name",default:"")
      let title=if value("running_title")!=""{value("running_title")}else{str(meta.title).clusters().slice(0,calc.min(str(meta.title).clusters().len(),28)).join("")}
      let center-label=if calc.even(n){[中文信息学报]}else{[#if first!=""{[#first#if people.len()>1{[等]}：]}#title]}
      grid(columns:(1fr,4fr,1fr),align:(left,center,right),
        linebox(if calc.even(n){str(n)}else{if issue!=""{[#issue 期]}},s:9pt),
        mid(center-label,s:9pt,leading:2pt),
        linebox(if calc.even(n){if vol!=""{[第#vol 卷]}}else{str(n)},s:9pt))
      v(2pt);line(length:100%,stroke:.45pt)
    }
  }
  let unit-list(a,k)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="").map(u=>u.at(if k=="affiliation_en"{"name_en"}else{"name"},default:""))
  let units=people.map(a=>unit-list(a,"affiliation")).flatten().dedup()
  let author-lines(english:false)={
    let fields=if english{"name_en"}else{"name"}
    let valid=people.filter(a=>a.at(fields,default:"")!="")
    if valid.len()>0{
      mid(valid.map(a=>{
        let nums=unit-list(a,"affiliation").dedup().map(x=>units.position(y=>y==x)).filter(i=>i!=none).map(i=>str(i+1))
        [#a.at(fields)#if nums.len()>0{super(nums.join(","))}]
      }).join(if english{", "}else{[　]}),font:if english{en}else{song},s:if english{10.5pt}else{14pt})
      let texts=units.enumerate().map(((i,u))=>{
        let t=if english{people.map(a=>{
          let n=unit-list(a,"affiliation").position(x=>x==u)
          if n==none{""}else{unit-list(a,"affiliation_en").at(n,default:"")}
        }).find(x=>x!="")}else{u}
        if t not in (none,""){[#(i+1). #t]}
      }).filter(x=>x not in (none,[]))
      if texts.len()>0{v(4pt);mid([( #texts.join(if english{"; "}else{"；"}) )],font:if english{en}else{song},s:9pt,leading:3pt)}
    }
  }
  let notes={
    if value("received")!=""{[收稿日期：#value("received")]}
    if value("revised")!=""{[；定稿日期：#value("revised")]}
    if not blind and value("funding")!=""{if value("received")!="" or value("revised")!=""{linebreak()};[基金项目：#value("funding")]}
  }
  let note-ink=notes not in (none,[])
  let chars=(value("received")+value("revised")+(if blind{""}else{value("funding")})).clusters().len()
  let extra=if note-ink{18pt+11pt*calc.ceil(chars/52)}else{0pt}
  let footer=context if here().page()==1 and note-ink{
    line(length:43mm,stroke:.45pt);v(2pt);linebox(notes,s:7.5pt,j:true,leading:3pt)
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(width:570.95pt,height:780pt,columns:2,margin:(left:45.35pt,right:45.35pt,top:45pt,bottom:16pt+extra),
    header-ascent:7pt,header:header,footer:footer,footer-descent:3pt)
  set columns(gutter:21.2pt)
  set text(font:song,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:4pt,spacing:4pt)
  let front()={
    if value("article_id")!=""{linebox([文章编号：#value("article_id")],s:9pt);v(7pt)}
    mid(meta.title,font:hei,s:16pt,w:"bold",leading:5pt)
    if people.len()>0{v(8pt);author-lines()}
    v(6pt)
    if has("abstract"){linebox([#text([摘要：],font:hei,weight:"bold")#slots.abstract],font:kai,s:9pt,j:true,leading:5.5pt)}
    if meta.keywords_list.len()>0{v(2pt);linebox([#text([关键词：],font:hei,weight:"bold")#meta.keywords_list.join("；")],font:kai,s:9pt,j:true)}
    if value("clc")!="" or value("doc_code")!=""{
      v(2pt);linebox([#if value("clc")!=""{[中图分类号：#value("clc")]}#if value("doc_code")!=""{[　　文献标识码：#value("doc_code")]}],s:9pt)
    }
    if value("title_en")!=""{v(8pt);mid(value("title_en"),font:en,s:14pt,w:"bold",leading:6pt)}
    if people.any(a=>a.at("name_en",default:"")!=""){v(6pt);author-lines(english:true)}
    if has("abstract-en"){
      v(5pt);linebox([#strong[Abstract: ]#slots.at("abstract-en")],font:en,s:9pt,j:true,leading:4.5pt)
    }
    if meta.keywords_en_list.len()>0{v(3pt);linebox([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:en,s:10.5pt,j:true)}
    v(11pt)
  }
  context if measure(front(),width:width).height<=585pt{
    place(top,scope:"parent",float:true,clearance:0pt,block(width:100%,front()))
  }else{set page(columns:1);front()}
  let children(c)=if c.func()==[].func(){c.children}else{(c,)}
  let one=children(slots.body).find(k=>k.func()==heading and k.depth==1)
  let start=if one!=none and repr(one.body).match(regex("引言|绪论|前言|概论|导论|[Ii]ntroduction"))!=none{1}else{0}
  set heading(numbering:(..a)=>{
    let s=a.pos()
    numbering("1.1",s.first() - start,..s.slice(1))
  })
  show heading:it=>context{
    let n=if it.numbering!=none{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.7em)]}else{[]}
    block(sticky:true,above:if it.level==1{9pt}else{5pt},below:if it.level==1{5pt}else{4pt},
      linebox([#n#it.body],font:if it.level<=2{hei}else{song},s:if it.level==1{12pt}else{10.5pt},w:if it.level<=2{"bold"}else{"regular"},leading:3pt))
  }
  show regex("[!-~]{55,}"): it=>it.text.clusters().chunks(10).map(x=>x.join("")).join(sym.zws)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  set footnote.entry(indent:0pt,gap:2pt,clearance:7pt,separator:line(length:33mm,stroke:.45pt))
  show footnote.entry:set text(font:song,size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,justify:false,leading:3pt)
  set figure(gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(font:song,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:0pt)
  set figure.caption(separator:h(.5em))
  set table(stroke:none,align:center+horizon,inset:(x:2pt,y:2.5pt))
  show table:set text(font:song,size:9pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:0pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,
        table.header(table.hline(stroke:1pt),..h.children,table.hline(stroke:.55pt)),
        ..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  slots.body
  if not blind and has("acknowledgements"){
    v(5pt);linebox([#strong[致谢]　#slots.acknowledgements],s:9pt,j:true)
  }
  if has("bibliography"){
    block(sticky:true,above:7pt,below:5pt,mid([参考文献],font:hei,s:10.5pt,w:"bold"))
    render-bib(slots.bibliography,size:9pt,leading:3.5pt,hanging-indent:14pt,entry-spacing:2.5pt)
  }
  if has("appendix"){
    heading([附录],numbering:none)
    for a in children(slots.appendix){
      if a.func()==heading{keep-label(a,heading(a.body,level:calc.max(2,a.depth),numbering:none))}else{a}
    }
  }
  if not blind{
    let bio=people.slice(0,calc.min(3,people.len()))
    let active=bio.any(a=>a.at("biography",default:"")!="" or a.at("research",default:"")!="")
    if has("biography") or active{v(7pt)}
    if has("biography"){
      show figure.where(kind:image):f=>f.body
      show image: set align(left)
      linebox(slots.biography,s:7.5pt,j:true)
    }else if active{
      for a in bio{
        let details=(a.at("degree",default:""),a.at("title",default:""),if a.at("research",default:"")!=""{[主要研究领域为#a.research]}else{[]}).filter(x=>x not in ("",[]))
        if details.len()>0 or a.at("biography",default:"")!=""{
          let corr=if a.at("corresponding",default:false)==true{[通信作者，]}else{[]}
          linebox([#strong(a.name)#if a.at("birth_year",default:"")!=""{[（#a.birth_year—）]}，#corr
            #if a.at("biography",default:"")!=""{a.biography}else{details.join("，")}。
            #if a.at("email",default:"")!=""{[#linebreak()E-mail：#link("mailto:"+a.email,a.email)]}],s:7.5pt,j:true)
          v(4pt)
        }
      }
    }
  }
}
