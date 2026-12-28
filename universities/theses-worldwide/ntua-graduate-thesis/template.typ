#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let vmeta(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let contents(x)=x not in (none,[],[ ],"")
  let en=vmeta("language")=="english"
  let phd=vmeta("degree")=="doctoral"
  let print=vmeta("edition")=="print"
  let roman=if vmeta("roman_style")=="lower"{"i"}else{"I"}
  let paper=(paper:"a4",margin:(left:31.7mm,right:31.7mm,top:25.4mm,bottom:25.4mm))
  let author=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let private(k)=if meta.is_blind{""}else{vmeta(k)}
  let title-zh=if en{vmeta("title_zh")}else{vmeta("title")}
  let title-en=if en{vmeta("title")}else{vmeta("title_en")}
  let degree=if phd{[博士學位論文]}else{[碩士學位論文]}
  let bf=if en{latin-serif}else{if vmeta("chinese_font")=="kai"{zh-kai}else{zh-serif}}
  let spacing=if vmeta("line_spacing")=="single"{0pt}else{6pt}
  set document(title:vmeta("title"),author:if author==""{()}else{(author,)})
  set text(font:bf,size:12pt,top-edge:1em,bottom-edge:0pt,lang:if en{"en"}else{"zh"},region:if en{"US"}else{"TW"})
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:spacing,spacing:spacing+6pt)
  let center-line(x,size:14pt,font:zh-kai)=if contents(x){
    block(width:100%,{
      set text(font:font,size:size)
      set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
      align(center,x)
    })
  }
  let plain-image(x)={
    show figure:set figure(numbering:none,outlined:false)
    show figure:f=>f.body
    x
  }
  let mark=if contents(part("watermark")){
    align(center+horizon,move(dx:2in,dy:-5in,pdf.artifact(block(width:63mm,plain-image(part("watermark"))))))
  }else{none}
  let cover(watermark:none)=page(..paper,numbering:none,header:none,footer:none,background:watermark,{
    v(25pt)
    if vmeta("cover_layout")=="compact"{
      center-line([國立臺灣藝術大學 #vmeta("department") #degree])
      if private("supervisor")!=""{
        v(12pt)
        center-line([指導教授：#private("supervisor")])
      }
    }else{
      center-line([國立臺灣藝術大學],size:18pt)
      v(9pt)
      center-line(vmeta("department"),size:16pt)
      v(9pt)
      center-line(degree,size:16pt)
    }
    v(1.1fr)
    center-line(title-zh,size:18pt)
    if title-en!="" {v(12pt);center-line(title-en,size:16pt,font:latin-serif)}
    v(2.4fr)
    if vmeta("cover_layout")!="compact" and private("supervisor")!=""{
      center-line([指導教授：#private("supervisor")])
      v(8pt)
    }
    if author!=""{center-line([研究生：#author #if not en{[撰]}])}
    v(24pt)
    center-line(vmeta("date"))
    v(24pt)
  })
  if print{cover()}
  cover(watermark:if print{none}else{mark})
  let any-main=contents(slots.body) or contents(part("abstract")) or contents(part("abstract-zh")) or contents(part("abstract-en")) or contents(part("approval"))
  if any-main{
    if not meta.is_blind and contents(part("approval")){
      page(..paper,numbering:none,header:none,footer:none,{
        set par(first-line-indent:0pt,justify:false)
        part("approval")
      })
    }else if not meta.is_blind and author!=""{
      page(..paper,numbering:none,header:none,footer:none,{
        center-line([國立臺灣藝術大學],size:18pt)
        v(8pt)
        center-line(if phd{[博士學位考試委員會審定書]}else{[碩士學位考試委員會審定書]},size:16pt)
        v(24pt)
        set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:8pt)
        [本校 #vmeta("department") 研究生 #author 所提論文]
        parbreak()
        if title-zh!=""{[（中文名稱）#title-zh];parbreak()}
        if title-en!=""{[（英文名稱）#title-en];parbreak()}
        [經本委員會審定通過，特此證明。]
        v(36pt)
        [學位考試委員會]
        for j in range(3){v(16pt);line(length:75%,stroke:.5pt)}
        for item in (([指導教授：],private("supervisor")),([所長（系主任）：],private("director"))){
          v(12pt)
          grid(columns:(44mm,1fr),align:left+top,item.first(),block(width:100%,{item.last();v(18pt);line(length:100%,stroke:.5pt)}))
        }
        v(1fr)
        center-line(vmeta("approval_date"))
      })
    }
    let footer-style(num)=context{
      set text(font:latin-serif,size:12pt)
      set par(first-line-indent:0pt)
      align(center,counter(page).display(num))
    }
    set page(..paper,numbering:roman,header:none,footer:footer-style(roman),background:if print{none}else{mark})
    counter(page).update(1)
    let title-part(t,x,font:bf,listed:true)={
      show heading:h=>block(width:100%,sticky:true,below:18pt,{
        set text(font:font,size:18pt,weight:"bold")
        set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
        align(center,h.body)
      })
      heading(t,numbering:none,outlined:listed)
      set text(font:font)
      x
      pagebreak(weak:true)
    }
    if not meta.is_blind and contents(part("acknowledgements")){
      title-part(if en{[Acknowledgements]}else{[謝誌]},part("acknowledgements"))
    }
    let merge-primary(k) = {
    let a = part("abstract")
    let b = part(k)
    if b in (none, [], [ ]) or b == a { a }
    else if a in (none, [], [ ]) { b }
    else { a; parbreak(); b }
  }
  let abzh=if en{part("abstract-zh")}else{merge-primary("abstract-zh")}
    let aben=if en{merge-primary("abstract-en")}else{part("abstract-en")}
    if contents(abzh){
      title-part([摘要],{
        abzh
        if not en and meta.keywords_list.len()>0{v(12pt);block(width:100%,{set par(first-line-indent:0pt);[*關鍵字：*#meta.keywords_list.join("、")]})}
      },font:zh-serif)
    }
    if contents(aben){
      title-part([Abstract],{
        aben
        let kw=if en{meta.keywords_list}else{meta.keywords_en_list}
        if kw.len()>0{v(12pt);block(width:100%,{set par(first-line-indent:0pt);[*Keywords: *#kw.join(", ")]})}
      },font:latin-serif)
    }
    if contents(part("preface")){title-part(if en{[Preface]}else{[序]},part("preface"))}
    let nodes(x)=if x.has("children"){x.children}else{(x,)}
    if nodes(slots.body).any(n=>n.func()==heading){
      show outline.entry: e=>link(e.element.location(),e.indented(e.prefix(),[
        #e.body() #h(.25em)#box(width:1fr,e.fill)#h(.25em)#context {
          let main=query(<ntua-main>).first(default:none)
          numbering(if main!=none and e.element.location().page()>=main.location().page(){"1"}else{roman},..counter(page).at(e.element.location()))
        }
      ]))
      title-part(if en{[Table of Contents]}else{[目次]},outline(title:none,depth:3,indent:1em),listed:false)
      context if query(figure.where(kind:table)).filter(f=>f.outlined).len()>0{
        title-part(if en{[List of Tables]}else{[表目錄]},outline(title:none,target:figure.where(kind:table)),listed:false)
      }
      context if query(figure.where(kind:image)).filter(f=>f.outlined).len()>0{
        title-part(if en{[List of Figures]}else{[圖目錄]},outline(title:none,target:figure.where(kind:image)),listed:false)
      }
      if contents(part("abbreviations")){title-part(if en{[Abbreviations]}else{[縮寫及符號對照表]},part("abbreviations"))}
    }
    set page(..paper,numbering:"1",header:none,footer:footer-style("1"),background:if print{none}else{mark})
    counter(page).update(1)
    [#metadata(none)<ntua-main>]
    let reset()={
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
    }
    set heading(numbering:(..ns)=>{
      let a=ns.pos()
      if en{numbering("1.1",..a)}
      else if a.len()==1{[第#numbering("一",a.last())章]}
      else if a.len()==2{[第#numbering("一",a.last())節]}
      else if a.len()==3{[#numbering("一",a.last())、]}
      else if a.len()==4{[（#numbering("一",a.last())）]}
      else if a.len()==5{numbering("1.",a.last())}
      else if a.len()==6{numbering("(1)",a.last())}
      else{numbering("a.",a.last())}
    })
    show heading:h=>{
      if h.level==1{
        pagebreak(weak:true)
        reset()
      }
      let hz=if h.level==1{18pt}else if h.level==2{16pt}else if h.level==3{14pt}else{12pt}
      block(width:100%,sticky:true,above:if h.level==1{0pt}else{18pt},below:12pt,{
        set text(font:bf,size:hz,weight:"bold")
        set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
        if h.level==1{align(center,h)}else{align(left,h)}
      })
    }
    set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
    show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]})
    show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
    show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    set table(align:left+top,inset:4pt)
    show table.cell:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:if en{[Equation]}else{[式]})
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    slots.body
    if contents(part("bibliography")) or contents(part("bib_manual")){
      heading(if en{[References]}else{[參考文獻]},numbering:none)
      if slots.bib_entries.len()>0{
        if contents(part("bib_manual")){block(width:100%,part("bib_manual"));v(8pt)}
        let chinese=slots.bib_entries.filter(e=> e.lang=="zh")
        let foreign=slots.bib_entries.filter(e=> e.lang!="zh")
        if chinese.len()>0{
          if foreign.len()>0{block(width:100%,if en{[Chinese Sources]}else{[中文部分]});v(6pt)}
          oni-bib-default(mode:"grid",entries:chinese,leading:4pt,entry-spacing:6pt)
        }
        if foreign.len()>0{
          if chinese.len()>0{v(12pt);block(width:100%,if en{[Other-language Sources]}else{[外文部分]});v(6pt)}
          oni-bib-default(mode:"grid",entries:foreign,leading:4pt,entry-spacing:6pt)
        }
      }else if contents(part("bibliography")){
        render-bib(part("bibliography"),size:12pt,leading:4pt,entry-spacing:6pt)
      }else{part("bib_manual")}
    }
    if contents(part("appendix")){
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let a=ns.pos()
        if a.len()==1{[#if en{[Appendix]}else{[附錄]} #numbering("A",a.first())]}else{numbering("A.1",..a)}
      })
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      if not nodes(part("appendix")).any(n=>n.func()==heading and n.depth==1){heading([])}
      part("appendix")
    }
    if contents(part("vita")){heading(if en{[Author Biography]}else{[作者簡介]},numbering:none);part("vita")}
  }
}
