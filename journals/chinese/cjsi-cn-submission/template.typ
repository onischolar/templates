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
  let width=487.6pt
  let issue=value("issue")
  let vol=value("volume")
  let year=value("year")
  let month=value("month")
  let linebox(c,font:song,s:10.5pt,w:"regular",leading:4pt,j:false)=block(width:100%,{
    set par(first-line-indent:0pt,justify:j,leading:leading,spacing:0pt)
    text(c,font:font,size:s,weight:w,top-edge:s,bottom-edge:0pt)
  })
  let mid(c,font:song,s:10.5pt,w:"regular",leading:4pt)=align(center,linebox(c,font:font,s:s,w:w,leading:leading))
  let header=context if calc.odd(here().page()){
    grid(columns:(1fr,2.1fr,1fr),align:(left,center,right),
      linebox([#if vol!=""{[第#vol 卷]}#if issue!=""{[第#issue 期]}#linebreak()#if year!=""{[#year 年]}#if month!=""{[#month 月]}],s:10.5pt,leading:2.5pt),
      mid([仪　器　仪　表　学　报#linebreak()Chinese Journal of Scientific Instrument],s:10.5pt,leading:2.5pt),
      linebox([#if vol!=""{[Vol. #vol]}#if issue!=""{[ No. #issue]}],font:en,s:10.5pt))
    v(3pt);line(length:100%,stroke:.55pt)
  }
  let unit-list(a,key)=a.affiliation_list.filter(u=>u.name!="").map(u=>if key=="affiliation_en"{u.at("name_en",default:"")}else{u.name})
  let units=people.map(a=>unit-list(a,"affiliation")).flatten().dedup()
  let author-lines(english:false)={
    let fields=if english{"name_en"}else{"name"}
    let valid=people.filter(a=>a.at(fields,default:"")!="")
    if valid.len()>0{
      mid(valid.map(a=>{
        let nums=unit-list(a,"affiliation").dedup().map(x=>units.position(y=>y==x)).filter(i=>i!=none).map(i=>str(i+1))
        [#a.at(fields)#if nums.len()>0{super(nums.join(","))}#if a.at("corresponding",default:false)==true{super("*")}]
      }).join(if english{", "}else{[　]}),font:if english{en}else{kai},s:10.5pt)
      let texts=units.enumerate().map(((i,u))=>{
        let t=if english{people.map(a=>{
          let n=unit-list(a,"affiliation").position(x=>x==u)
          if n==none{""}else{unit-list(a,"affiliation_en").at(n,default:"")}
        }).find(x=>x!="")}else{u}
        if t not in (none,""){[#(i+1). #t]}
      }).filter(x=>x not in (none,[]))
      if texts.len()>0{v(4pt);mid([(#if english{emph(texts.join("; "))}else{texts.join("；")})],font:if english{en}else{song},s:9pt,leading:3pt)}
    }
  }
  let notes={
    if value("received")!=""{[收稿日期：#value("received")　Received Date: #value("received")]}
    if not blind and value("funding")!=""{if value("received")!=""{linebreak()};[\* 基金项目：#value("funding")]}
  }
  let note-ink=notes not in (none,[])
  let chars=(value("received")+(if blind{""}else{value("funding")})).clusters().len()
  let extra=if note-ink{12pt+11pt*calc.ceil(chars/65)}else{0pt}
  let footer=context if here().page()==1 and note-ink{linebox(notes,s:9pt,j:true,leading:3pt)}
  show:oni-academic-defaults
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",columns:2,margin:(left:53.85pt,right:53.85pt,top:107.75pt,bottom:56.7pt+extra),
    header-ascent:38pt,header:header,footer:footer,footer-descent:5pt)
  set columns(gutter:21.2pt)
  set text(font:song,size:10pt,lang:"zh",top-edge:10pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:3.8pt,spacing:3.8pt)
  let item(c,font:song)=block(width:100%,{
    set par(first-line-indent:(amount:6pt,all:true),justify:true,leading:5pt,spacing:0pt)
    text(c,font:font,size:9pt)
  })
  let front()={
    v(20.5pt)
    mid(meta.title,font:hei,s:22pt,w:"bold",leading:5.5pt)
    if people.len()>0{v(6pt);author-lines()}
    v(10pt)
    let zh=slots.at("abstract",default:[])
    if zh not in (none,[]){item([摘　要：#zh])}
    if meta.keywords_list.len()>0{item([关键词：#meta.keywords_list.join("; ")])}
    if value("clc")!="" or value("doc_code")!="" or value("standard_code")!=""{
      item([#if value("clc")!=""{[中图分类号：#value("clc")]}
        #if value("doc_code")!=""{[　文献标识码：#value("doc_code")]}
        #if value("standard_code")!=""{[　国家标准分类代码：#value("standard_code")]}])
    }
    if value("title_en")!=""{v(20.5pt);mid(value("title_en"),font:en,s:14pt,leading:3pt)}
    if people.any(a=>a.at("name_en",default:"")!=""){v(6pt);author-lines(english:true);v(12pt)}
    let ab=slots.at("abstract-en",default:[])
    if ab not in (none,[]){item([Abstract: #ab],font:en)}
    if meta.keywords_en_list.len()>0{item([Keywords: #meta.keywords_en_list.join("; ")],font:en)}
    v(7pt)
  }
  context if measure(front(),width:width).height<=566pt{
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
    block(sticky:true,above:if it.level==1{6pt}else{0pt},below:if it.level==1{6pt}else{0pt},
      linebox([#n#it.body],font:if it.level<=2{hei}else{song},s:if it.level==1{12pt}else{10pt},w:if it.level<=2{"bold"}else{"regular"},leading:3pt))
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
  show figure.where(kind:table):set text(size:7.5pt)
  show figure.where(kind:table):set figure(gap:3pt)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set text(font:hei,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:0pt)
  set figure.caption(separator:h(.5em))
  set table(stroke:none,align:center+horizon,inset:(x:2pt,y:2.5pt))
  show table:set text(font:song,size:7.5pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:0pt)
  let centered(c,font:hei)=mid(c,font:font,s:9pt,w:"bold",leading:3pt)
  show figure.where(kind:image):f=>{
    show block.where(above:.35em):b=>if f.caption!=none and b.body.func()!=align{
      let first=b.body.at("children",default:(b.body,)).first().at("text",default:"")
      if first.starts-with("("){b}else{context centered([Fig.#f.caption.counter.display(f.numbering) #b.body],font:en)}
    }else{b}
    f
  }
  show figure.where(kind:table):f=>context{
    let cs=f.body.at("children",default:())
    let n=if f.caption!=none and f.numbering!=none{f.caption.counter.display(f.numbering)}else{[]}
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
      }else{t}
    }
    let rendered=block(breakable:true,above:7pt,below:7pt,if f.caption!=none and cs.len()==2 and cs.first().func()==table{
      f.caption
      {show align:_=>[];show block.where(above:.35em):b=>if b.body.func()!=align{block(sticky:true,width:100%,above:2pt,centered([Table #n #b.body],font:en))};cs.last()}
      v(6pt);cs.first()
      {show block:b=>if b.body.func()==align{b};cs.last()}
    }else{f})
    if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:6pt,rendered)}else{rendered}
  }
  slots.body
  if not blind and has("acknowledgements"){
    v(5pt);linebox([#strong[致谢]　#slots.acknowledgements],s:9pt,j:true)
  }
  if has("bibliography"){
    block(sticky:true,above:7pt,below:5pt,linebox([参考文献],font:hei,s:10.5pt,w:"bold"))
    render-bib(slots.bibliography,size:9pt,leading:3.5pt,hanging-indent:14pt,entry-spacing:0pt)
  }
  if has("appendix"){
    heading([附录],numbering:none)
    for a in children(slots.appendix){
      if a.func()==heading{keep-label(a,heading(a.body,level:calc.max(2,a.depth),numbering:none))}else{a}
    }
  }
  if not blind{
    let bio=people.filter(a=>a.at("biography",default:"")!="" or a.at("biography_en",default:"")!="")
    if has("biography") or bio.len()>0{
      block(sticky:true,above:8pt,below:4pt,linebox([作者简介],font:hei,s:10.5pt,w:"bold"))
      if has("biography"){
        show figure.where(kind:image):f=>f.body
        show image: set align(left)
        set image(width:19.31mm)
        linebox(slots.biography,s:9pt,j:true)
      }else{
        for a in bio{
          if a.at("biography",default:"")!=""{
            let corr=if a.at("corresponding",default:false)==true{[（通信作者）]}else{[]}
            linebox([#a.name#corr，#a.biography],s:9pt,j:true)
          }
          if a.at("email",default:"")!=""{linebox([E-mail：#link("mailto:"+a.email,a.email)],s:9pt)}
          if a.at("biography_en",default:"")!=""{
            let corr=if a.at("corresponding",default:false)==true{[ (Corresponding Author)]}else{[]}
            linebox([#a.at("name_en",default:"")#corr #a.biography_en],font:en,s:9pt,j:true)
          }
          v(3pt)
        }
      }
    }
  }
}
