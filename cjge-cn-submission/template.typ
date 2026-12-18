#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  let value(k)={let a=meta.at(k,default:none);if a==none{""}else{str(a)}}
  let has(k)=slots.at(k,default:none) not in (none,[])
  let en=latin-serif
  let song=en+zh-serif
  let hei=latin-serif.slice(0,-2)+zh-sans
  let fang=latin-serif+zh-fangsong
  let width=504.5pt
  let linebox(c,font:song,s:10.5pt,w:"regular",leading:4pt,j:false)=block(width:100%,{
    set par(first-line-indent:0pt,justify:j,leading:leading,spacing:0pt)
    text(c,font:font,size:s,weight:w,top-edge:s,bottom-edge:0pt)
  })
  let mid(c,font:song,s:10.5pt,w:"regular",leading:4pt)=align(center,linebox(c,font:font,s:s,w:w,leading:leading))
  let header=context{
    let i=here().page()
    set text(font:song,size:9pt)
    set par(first-line-indent:0pt,leading:2pt)
    if i==1{
      align(center,[岩　土　工　程　学　报#linebreak()Chinese Journal of Geotechnical Engineering])
    }else if calc.even(i){
      grid(columns:(1fr,2fr,1fr),align:(left,center,right),str(i),[岩　土　工　程　学　报],[])
    }else{
      let title=if value("short_title")!=""{value("short_title")}else{meta.title.clusters().slice(0,calc.min(26,meta.title.clusters().len())).join()}
      let who=if people.len()>0{[#people.first().name#if people.len()>1{[，等]} . ]}else{[]}
      grid(columns:(1fr,5fr,1fr),align:(left,center,right),[],[#who#title],str(i))
    }
    v(2pt);line(length:100%,stroke:.45pt)
  }
  let entries=if not blind{value("affiliation_lines").split("\n").filter(x=>x!="").map(x=>x.split("|"))}else{()}
  let explicit=entries.map(x=>x.first()).filter(x=>x!="").dedup()
  let known=(explicit+people.map(a=>a.at("affiliation",default:"")).filter(x=>x not in ("",none))).dedup()
  let blocks(a)={
    let parse(u)=if u in ("",none){()}
    else if u in explicit{(u,)}
    else{
      let prefix=known.sorted(key:x=>0-x.len()).find(x=>u.starts-with(x+", ") and u.slice(x.len()+2) in known)
      if prefix==none{(u,)}else{parse(prefix)+parse(u.slice(prefix.len()+2))}
    }
    parse(a.at("affiliation",default:"")).dedup()
  }
  let units=people.map(blocks).flatten().dedup()
  let author-lines(english:false)={
    let fields=if english{"name_en"}else{"name"}
    let valid=people.filter(a=>a.at(fields,default:"")!="")
    if valid.len()>0{
      mid(valid.map(a=>{
        let nums=blocks(a).map(x=>units.position(y=>y==x)).filter(i=>i!=none).map(i=>str(i+1))
        [#a.at(fields)#if nums.len()>0{super(nums.join(","))}#if a.at("corresponding",default:false)==true{super("*")}]
      }).join(if english{", "}else{[　]}),font:if english{en}else{fang},s:10.5pt)
      let texts=units.enumerate().map(((i,u))=>{
        let item=entries.find(x=>x.first()==u)
        let a=people.find(a=>blocks(a)==(u,) and a.at("affiliation_en",default:"")!="")
        let t=if not english{u}else if item!=none{item.at(1,default:"")}else if a!=none{a.affiliation_en}else{""}
        if t not in (none,""){[#(i+1). #t]}
      }).filter(x=>x not in (none,[]))
      if texts.len()>0{v(4pt);mid([(#if english{texts.join("; ")}else{texts.join("；")})],font:if english{en}else{song},s:7.5pt,leading:3pt)}
    }
  }
  let corres=people.filter(a=>a.at("corresponding",default:false)==true and a.at("email",default:"")!="")
  let has-fund=not blind and value("funding")!=""
  let note-ink=has-fund or corres.len()>0
  let notes={
    if has-fund{[基金项目：#value("funding")]}
    if corres.len()>0{
      if has-fund{linebreak()}
      [\*通信作者：#corres.map(a=>[#a.name（#link("mailto:"+a.email)）]).join([；])]
    }
  }
  let chars=((if has-fund{value("funding")}else{""})+corres.map(a=>a.name+a.email).join()).clusters().len()
  let extra=if note-ink{12pt+12pt*calc.ceil(chars/65)}else{0pt}
  let footer=context if here().page()==1 and note-ink{linebox(notes,s:9pt,j:true,leading:3pt)}
  show:oni-academic-defaults
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",columns:2,margin:(left:46.8pt,right:43.95pt,top:70.9pt,bottom:51.05pt+extra),
    header:header,header-ascent:15pt,footer:footer,footer-descent:5pt)
  set columns(gutter:21pt)
  set text(font:song,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:5.1pt,spacing:5.1pt)
  let item(c,font:song)=block(width:100%,{
    set par(first-line-indent:(amount:6pt,all:true),justify:true,leading:5pt,spacing:0pt)
    text(c,font:font,size:9pt,top-edge:9pt,bottom-edge:0pt)
  })
  let front()={
    mid(meta.title,font:hei,s:22pt,w:"bold",leading:5.5pt)
    if people.len()>0{v(6pt);author-lines()}
    v(10pt)
    let zh=slots.at("abstract",default:[])
    if zh not in (none,[]){item([摘　要：#zh])}
    if meta.keywords_list.len()>0{item([关键词：#meta.keywords_list.join("; ")])}
    if value("clc")!="" or value("doc_code")!=""{
      item([#if value("clc")!=""{[中图分类号：#value("clc")]}
        #if value("doc_code")!=""{[　文献标识码：#value("doc_code")]}])
    }
    if not blind{
      let bio=slots.at("biography",default:[])
      let first=people.at(0,default:(:))
      if bio not in (none,[]){item([#strong[作者简介：]#bio])}
      else if first.at("biography",default:"")!=""{item([#strong[作者简介：]#first.name #first.biography #if first.at("email",default:"")!=""{[ E-mail: #link("mailto:"+first.email)]}])}
    }
    if value("title_en")!=""{v(10pt);mid(value("title_en"),font:en,s:14pt,w:"bold",leading:3pt)}
    if people.any(a=>a.at("name_en",default:"")!=""){v(6pt);author-lines(english:true);v(12pt)}
    let ab=slots.at("abstract-en",default:[])
    if ab not in (none,[]){item([Abstract: #ab],font:en)}
    if meta.keywords_en_list.len()>0{item([Key words: #meta.keywords_en_list.join("; ")],font:en)}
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
    if s.len()==3{numbering("(1)",s.last())}
    else if s.len()>=4{numbering("a)",s.last())}
    else{numbering("1.1",s.first() - start,..s.slice(1))}
  })
  show heading:it=>context{
    let n=if it.numbering!=none{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.7em)]}else{[]}
    block(sticky:true,above:if it.level==1{20.7pt}else{5.1pt},below:5.1pt,
      linebox([#n#it.body],font:if it.level<=2{hei}else{song},s:if it.level==1{14pt}else{10.5pt},w:if it.level<=2{"bold"}else{"regular"},leading:3pt))
  }
  show regex("[!-~]{55,}"): it=>it.text.clusters().chunks(10).map(x=>x.join("")).join(sym.zws)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  set footnote(numbering:"(1)")
  set footnote.entry(indent:0pt,gap:2pt,clearance:7pt,separator:line(length:33mm,stroke:.45pt))
  show footnote.entry:set text(font:song,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,justify:false,leading:3pt)
  set figure(gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set text(size:9pt)
  show figure.where(kind:table):set figure(gap:3pt)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set text(font:hei,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:0pt)
  set figure.caption(separator:h(.5em))
  set table(stroke:none,align:center+horizon,inset:(x:2pt,y:2.5pt))
  show table:set text(font:song,size:9pt)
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
    block(breakable:true,above:7pt,below:7pt,if f.caption!=none and cs.len()==2 and cs.first().func()==table{
      f.caption
      {show align:_=>[];show block.where(above:.35em):b=>if b.body.func()!=align{block(sticky:true,width:100%,above:2pt,centered([Table #n #b.body],font:en))};cs.last()}
      v(3pt);cs.first()
      {show block:b=>if b.body.func()==align{b};cs.last()}
    }else{f})
  }
  let names=(theorem:"定理",lemma:"引理",corollary:"推论",definition:"定义",proof:"证明",example:"例",proposition:"命题",algorithm:"算法",remark:"注")
  show figure:f=>{
    if f.kind not in names.keys(){f}else{
      let k=upper(f.kind.first())+f.kind.slice(1)
      show text.where(text:k):_=>names.at(f.kind)
      f
    }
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
      if a.func()==heading{heading(a.body,level:calc.max(2,a.depth),numbering:none)}else{a}
    }
  }
}
